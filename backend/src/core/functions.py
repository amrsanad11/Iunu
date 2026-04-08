def success(data=None):
    return {"status": "success", "data": data}

def error(message):
    return {"status": "error", "message": message}

def warning(message):
    return {"status": "warning", "message": message}

def info(message):
    return {"status": "info", "message": message}

def debug(message):
    return {"status": "debug", "message": message}

def exception(message):
    return {"status": "exception", "message": message}

def fatal(message):
    return {"status": "fatal", "message": message}


