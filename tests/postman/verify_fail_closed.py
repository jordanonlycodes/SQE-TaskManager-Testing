"""Verify that a failed create cannot act on an old task ID.

Run only against the disposable local server started by run_isolated_app.py.
This intentionally failing Newman run is separate from the successful collection run.
"""
import argparse
import json
import subprocess
import urllib.error
import urllib.request
from pathlib import Path


def request(method, url, payload=None):
    data = None if payload is None else json.dumps(payload).encode("utf-8")
    headers = {"Content-Type": "application/json"} if payload is not None else {}
    with urllib.request.urlopen(
        urllib.request.Request(url, data=data, headers=headers, method=method), timeout=10
    ) as response:
        body = response.read()
        return response.status, json.loads(body) if body else None


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--collection", required=True, type=Path)
    parser.add_argument("--newman-js", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()
    collection_path = args.collection.resolve(strict=True)
    newman_js = args.newman_js.resolve(strict=True)
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    source = json.loads(collection_path.read_text(encoding="utf-8"))
    base_url = next(v["value"] for v in source["variable"] if v["key"] == "base_url")
    if base_url != "http://127.0.0.1:5000":
        raise SystemExit("Controlled failure verification requires the isolated localhost server")

    status, sentinel = request(
        "POST", base_url + "/tasks", {"title": "Protected stale-ID sentinel"}
    )
    if status != 201 or not isinstance(sentinel.get("id"), int):
        raise RuntimeError("Could not seed a protected task")
    task_id = sentinel["id"]
    result = {"sentinel_before": sentinel, "seed_status": status}
    try:
        for variable in source["variable"]:
            if variable["key"] == "task_id":
                variable["value"] = str(task_id)  # deliberately stale
        create = next(item for item in source["item"] if item["name"] == "02 Create valid task")
        create["request"]["body"]["raw"] = '{"deadline":"2026-12-01"}'
        controlled_collection = output / "controlled_failure_collection.json"
        controlled_collection.write_text(
            json.dumps(source, indent=2, ensure_ascii=False) + "\n", encoding="utf-8"
        )
        report_path = output / "controlled_failure_results.json"
        process = subprocess.run(
            [
                "node",
                str(newman_js),
                "run",
                str(controlled_collection),
                "--reporters",
                "cli,json",
                "--reporter-json-export",
                str(report_path),
            ],
            text=True,
            encoding="utf-8",
            errors="replace",
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            timeout=60,
        )
        (output / "controlled_failure_console.txt").write_text(
            process.stdout, encoding="utf-8"
        )
        report = json.loads(report_path.read_text(encoding="utf-8"))
        executions = report["run"]["executions"]
        names = [entry["item"]["name"] for entry in executions]
        failures = report["run"]["failures"]
        try:
            _, after = request("GET", f"{base_url}/tasks/{task_id}")
        except urllib.error.HTTPError as exc:
            after = None
            result["sentinel_after_http_error"] = exc.code
        result.update(
            {
                "newman_exit_code": process.returncode,
                "executed_items": names,
                "failure_count": len(failures),
                "creation_failure_visible": any(
                    item.get("source", {}).get("name") == "02 Create valid task"
                    or item.get("parent", {}).get("name") == "02 Create valid task"
                    for item in failures
                ),
                "skip_reason_visible": "Creation failed validation; skipping" in process.stdout,
                "dependent_http_executions": [
                    name
                    for name in names
                    if name
                    in {
                        "03 Retrieve created task",
                        "04 Update created task",
                        "04a Read back updated task",
                        "05 Delete created task",
                        "06 Retrieve deleted task",
                    }
                ],
                "sentinel_after": after,
                "sentinel_unchanged": after == sentinel,
                "final_list_check_executed": "09 Verify list unchanged after rejected creations" in names,
            }
        )
    finally:
        try:
            cleanup_status, _ = request("DELETE", f"{base_url}/tasks/{task_id}")
        except urllib.error.HTTPError as exc:
            cleanup_status = exc.code
        result["sentinel_cleanup_status"] = cleanup_status
        (output / "controlled_failure_safety_check.json").write_text(
            json.dumps(result, indent=2) + "\n", encoding="utf-8"
        )

    print(json.dumps(result, indent=2))
    if not (
        result["newman_exit_code"] != 0
        and result["failure_count"] > 0
        and result["creation_failure_visible"]
        and result["skip_reason_visible"]
        and not result["dependent_http_executions"]
        and result["sentinel_unchanged"]
        and result["final_list_check_executed"]
        and result["sentinel_cleanup_status"] == 204
    ):
        raise SystemExit("Fail-closed verification did not meet every safety condition")


if __name__ == "__main__":
    main()
