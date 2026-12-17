def camel_case_to_snake_case(str_in: str) -> str:
    """
    Converts a CamelCase class name to a plural snake_case table name.

    User -> users
    TaskCategory -> task_categories
    WorkspaceMembers -> workspace_members
    """
    res = []
    for idx, char in enumerate(str_in):
        if char.isupper() and idx != 0:
            res.append('_')
        res.append(char.lower())
    if res[-1] == 's':
        return ''.join(res)
    if res[-1] == 'y':
        res.pop()
        return f"{''.join(res)}ies"
    return f"{''.join(res)}s"
