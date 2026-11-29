"""Five original basis-path cases with fail-closed, test-owned SQLite isolation."""
from datetime import date
import os
from pathlib import Path
import tempfile

import pytest
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from models import Task
import services
from services import TaskService, TaskNotFoundError


ISOLATION_MARKER = "SQE-WB-ISOLATED-DATABASE\n"
SessionLocal = None  # Assigned only after the autouse fixture validates isolation.


def designated_testing_directory():
    """Require an explicitly marked, direct child of the OS temporary directory."""
    value = os.environ.get("SQE_WB_TMPDIR")
    if not value:
        raise RuntimeError("Refusing table operations: SQE_WB_TMPDIR is required")
    supplied = Path(value)
    if not supplied.is_absolute() or supplied.is_symlink():
        raise RuntimeError("Testing directory must be absolute and not a symlink")
    root = supplied.resolve(strict=True)
    if (not root.is_dir() or root.parent != Path(tempfile.gettempdir()).resolve()
            or not root.name.startswith("sqe-whitebox-")):
        raise RuntimeError("Use a dedicated /tmp/sqe-whitebox-* temporary directory")
    marker = root / ".sqe-whitebox-isolation"
    if marker.is_symlink() or not marker.is_file() or marker.read_text() != ISOLATION_MARKER:
        raise RuntimeError("Missing or invalid explicit white-box isolation marker")
    return root


def verify_database_isolation(engine, root):
    """Fail before every destructive call, including teardown and symlink changes."""
    if designated_testing_directory() != root:
        raise RuntimeError("Designated testing directory changed")
    if engine.url.get_backend_name() != "sqlite" or not engine.url.database:
        raise RuntimeError("Only an isolated file-backed SQLite database is permitted")
    configured = Path(engine.url.database)
    resolved = configured.resolve()
    original_database = Path(services.__file__).resolve().parent / "tasks.db"
    if (not configured.is_absolute() or configured.is_symlink()
            or not resolved.is_relative_to(root) or resolved != root / "tasks.db"
            or resolved == original_database.resolve()):
        raise RuntimeError("Refusing table operations outside the designated testing directory")
    return resolved


@pytest.fixture(autouse=True)
def setup_database(monkeypatch):
    global SessionLocal
    root = designated_testing_directory()
    database_path = root / "tasks.db"
    # Use an absolute test-owned engine, never the application's relative engine.
    engine = create_engine("sqlite:///" + str(database_path))
    try:
        verify_database_isolation(engine, root)
        SessionLocal = sessionmaker(bind=engine, expire_on_commit=False)
        monkeypatch.setattr(services, "SessionLocal", SessionLocal)
        verify_database_isolation(engine, root)
        Task.metadata.drop_all(engine)
        verify_database_isolation(engine, root)
        Task.metadata.create_all(engine)
        yield
    finally:
        try:
            verify_database_isolation(engine, root)
            Task.metadata.drop_all(engine)
        finally:
            engine.dispose()
            SessionLocal = None


# Create a task directly in the database
def create_original_task():
    session = SessionLocal()

    try:
        task = Task(
            title="Original Task",
            deadline=date(2026, 12, 1),
            completed=False
        )

        session.add(task)
        session.commit()
        session.refresh(task)

        return task.id

    finally:
        session.close()


# Retrieve the stored values from the database
def read_task(task_id):
    session = SessionLocal()

    try:
        task = session.get(Task, task_id)

        return (
            task.title,
            task.deadline,
            task.completed
        )

    finally:
        session.close()


# WB-001: Path P1
# Task does not exist
def test_wb001_nonexistent_task():

    service = TaskService()

    with pytest.raises(TaskNotFoundError):
        service.update_task(99999)


# WB-002: Path P2
# No optional arguments supplied
def test_wb002_no_updates():

    service = TaskService()
    task_id = create_original_task()

    service.update_task(task_id)

    assert read_task(task_id) == (
        "Original Task",
        date(2026, 12, 1),
        False
    )


# WB-003: Path P3
# Update only the title
def test_wb003_title_only():

    service = TaskService()
    task_id = create_original_task()

    service.update_task(
        task_id,
        title="Updated Task"
    )

    assert read_task(task_id) == (
        "Updated Task",
        date(2026, 12, 1),
        False
    )


# WB-004: Path P4
# Update only the deadline
def test_wb004_deadline_only():

    service = TaskService()
    task_id = create_original_task()

    service.update_task(
        task_id,
        deadline=date(2026, 12, 15)
    )

    assert read_task(task_id) == (
        "Original Task",
        date(2026, 12, 15),
        False
    )


# WB-005: Path P5
# Update only completion status
def test_wb005_completed_only():

    service = TaskService()
    task_id = create_original_task()

    service.update_task(
        task_id,
        completed=True
    )

    assert read_task(task_id) == (
        "Original Task",
        date(2026, 12, 1),
        True
    )