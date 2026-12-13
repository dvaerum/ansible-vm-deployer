__version__ = "0.1.0"

__all__ = ["VMManager", "AnsibleExecutor"]

# Lazy imports to avoid pulling in heavy dependencies (pydantic, click, rich)
# when only a submodule is needed.

def __getattr__(name: str):
    if name == "VMManager":
        from .vm_manager import VMManager
        return VMManager
    if name == "AnsibleExecutor":
        from .ansible_executor import AnsibleExecutor
        return AnsibleExecutor
    raise AttributeError(f"module {__name__!r} has no attribute {name!r}")
