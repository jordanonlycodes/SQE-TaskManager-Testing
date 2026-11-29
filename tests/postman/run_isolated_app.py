"""Run the pinned Flask app with a disposable, verified SQLite working directory.

Use this from the testing repository; the original application checkout is never
used as the process working directory. Stop the foreground server with Ctrl+C.
"""
import argparse
import json
import os
import sys
import tempfile
import threading
import time
from pathlib import Path


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--app-root", type=Path, required=True)
    parser.add_argument("--record", type=Path)
    parser.add_argument("--port", type=int, default=5000)
    parser.add_argument("--stop-file", type=Path, help="optional file created by another shell for graceful shutdown")
    args = parser.parse_args()

    if not args.app_root.is_absolute():
        raise SystemExit("--app-root must be an absolute path")
    app_root = args.app_root.resolve(strict=True)
    if not (app_root / "app.py").is_file() or not (app_root / "database.py").is_file():
        raise SystemExit("--app-root must be the original Task Manager checkout")
    if not 1 <= args.port <= 65535:
        raise SystemExit("Invalid port")
    record = args.record.resolve() if args.record else None
    stop_file = args.stop_file.resolve() if args.stop_file else None
    if record and (record == app_root or app_root in record.parents):
        raise SystemExit("Refusing to write a record in the original application checkout")
    if stop_file and (stop_file == app_root or app_root in stop_file.parents):
        raise SystemExit("Refusing a stop file in the original application checkout")
    if stop_file and stop_file.exists():
        raise SystemExit("Refusing an already-existing stop file")
    previous_cwd = Path.cwd()
    temporary = tempfile.TemporaryDirectory(prefix="sqe-taskmanager-api-")
    work_dir = Path(temporary.name).resolve(strict=True)
    temp_parent = Path(tempfile.gettempdir()).resolve(strict=True)
    expected_db = (work_dir / "tasks.db").resolve()
    engine = None
    report = {
        "original_app": str(app_root),
        "working_directory": str(work_dir),
        "expected_database": str(expected_db),
        "python_version": sys.version.split()[0],
        "port": args.port,
    }

    try:
        if work_dir.parent != temp_parent or not work_dir.name.startswith("sqe-taskmanager-api-"):
            raise RuntimeError("Refusing an unexpected temporary directory")
        if work_dir == app_root or app_root in work_dir.parents:
            raise RuntimeError("Working directory must be separate from the original checkout")
        os.chdir(work_dir)
        sys.dont_write_bytecode = True  # importing the original source must not create __pycache__ there
        sys.path.insert(0, str(app_root))
        from app import create_app  # import only after selecting disposable cwd
        from database import engine as app_engine

        engine = app_engine
        app = create_app()
        with engine.connect() as connection:
            databases = connection.exec_driver_sql("PRAGMA database_list").fetchall()
        db_files = [row[2] for row in databases if row[1] == "main"]
        if len(db_files) != 1:
            raise RuntimeError("Could not identify one main SQLite database")
        resolved_db = Path(db_files[0]).resolve(strict=True)
        if resolved_db != expected_db or resolved_db.parent != work_dir:
            raise RuntimeError(f"Refusing database outside disposable work directory: {resolved_db}")
        report["resolved_database"] = str(resolved_db)
        report["database_isolated"] = True
        print("ISOLATED_WORK_DIR=" + str(work_dir), flush=True)
        print("RESOLVED_SQLITE_DATABASE=" + str(resolved_db), flush=True)
        if record:
            record.parent.mkdir(parents=True, exist_ok=True)
            record.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
        from werkzeug.serving import make_server

        server = make_server("127.0.0.1", args.port, app, threaded=True)
        if stop_file:
            def watch_stop_file():
                while not stop_file.exists():
                    time.sleep(0.2)
                server.shutdown()

            threading.Thread(target=watch_stop_file, daemon=True).start()
        print(f"Serving isolated app on http://127.0.0.1:{args.port}", flush=True)
        try:
            server.serve_forever()
        finally:
            server.server_close()
    except KeyboardInterrupt:
        print("Server stopped by operator.", flush=True)
    finally:
        # app.run has returned or the interrupt has stopped this process.
        if engine is not None:
            engine.dispose()
        os.chdir(previous_cwd)
        if work_dir.parent != temp_parent or not work_dir.name.startswith("sqe-taskmanager-api-"):
            raise RuntimeError("Refusing cleanup of an unexpected directory")
        temporary.cleanup()
        report["disposable_directory_removed_after_server_stop"] = not work_dir.exists()
        if record:
            record.parent.mkdir(parents=True, exist_ok=True)
            record.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
        print("DISPOSABLE_WORK_DIR_REMOVED=" + str(not work_dir.exists()), flush=True)


if __name__ == "__main__":
    main()
