"""
Custom exceptions for the application
"""
from fastapi import HTTPException, status


class TwitterCloneException(Exception):
    """Base exception for application"""
    def __init__(self, message: str, status_code: int = 500):
        self.message = message
        self.status_code = status_code
        super().__init__(self.message)


class NotFoundError(TwitterCloneException):
    """Resource not found"""
    def __init__(self, resource: str, identifier: str = None):
        message = f"{resource} not found"
        if identifier:
            message = f"{resource} with id '{identifier}' not found"
        super().__init__(message, status_code=404)


class UnauthorizedError(TwitterCloneException):
    """Unauthorized access"""
    def __init__(self, message: str = "Unauthorized"):
        super().__init__(message, status_code=401)


class ForbiddenError(TwitterCloneException):
    """Forbidden action"""
    def __init__(self, message: str = "Forbidden"):
        super().__init__(message, status_code=403)


class BadRequestError(TwitterCloneException):
    """Bad request"""
    def __init__(self, message: str):
        super().__init__(message, status_code=400)


class ConflictError(TwitterCloneException):
    """Conflict - resource already exists"""
    def __init__(self, message: str):
        super().__init__(message, status_code=409)


class ValidationError(TwitterCloneException):
    """Validation error"""
    def __init__(self, message: str):
        super().__init__(message, status_code=422)
