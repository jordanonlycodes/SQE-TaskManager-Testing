from datetime import date

import pytest

from database import engine, SessionLocal
from models import Task
from services import TaskService, TaskNotFoundError


# Prepare a fresh database for every test
@pytest.fixture(autouse=True)
def setup_database():
    Task.metadata.drop_all(engine)
    Task.metadata.create_all(engine)

    yield

    Task.metadata.drop_all(engine)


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