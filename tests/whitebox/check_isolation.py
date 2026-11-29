"""Reproduce guard rejection checks; not additional formal WB cases."""
import importlib.util, os
from pathlib import Path
from sqlalchemy import create_engine
spec=importlib.util.spec_from_file_location("guarded_tests", os.environ["TEST_FILE"])
m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
root=m.designated_testing_directory()
checks=[]
def reject(name,fn):
    try:fn()
    except (RuntimeError,FileNotFoundError) as e:checks.append(name+": rejected ("+str(e)+")")
    else:raise AssertionError(name+" unexpectedly accepted")
del os.environ["SQE_WB_TMPDIR"]
reject("missing designation",m.designated_testing_directory)
os.environ["SQE_WB_TMPDIR"]=str(root)
marker=root/".sqe-whitebox-isolation";saved=marker.read_text();marker.unlink()
reject("missing marker",m.designated_testing_directory);marker.write_text(saved)
os.environ["SQE_WB_TMPDIR"]=os.environ["APP_DIR"]
reject("original application directory",m.designated_testing_directory)
os.environ["SQE_WB_TMPDIR"]=str(root)
engine=create_engine("sqlite:///"+os.environ["APP_DIR"]+"/tasks.db")
reject("original database engine",lambda:m.verify_database_isolation(engine,root));engine.dispose()
engine=create_engine("sqlite:///tasks.db")
reject("relative database URL",lambda:m.verify_database_isolation(engine,root));engine.dispose()
p=root/"tasks.db";p.unlink(missing_ok=True);p.symlink_to(Path(os.environ["APP_DIR"])/"tasks.db")
engine=create_engine("sqlite:///"+str(p))
reject("database symlink to original",lambda:m.verify_database_isolation(engine,root));engine.dispose();p.unlink()
print("\n".join(checks));print("6 isolation rejection checks passed; no table operations used by rejection checks")
