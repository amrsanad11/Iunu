# core/utils/pagination.py

def get_pagination_params(page: int = 1, per_page: int = 10):
    page = max(page, 1)
    per_page = min(max(per_page, 1), 100)
    offset = (page - 1) * per_page
    return offset, per_page

# core/utils/pagination.py

def paginate(page: int = 1, limit: int = 10):
    if page < 1: page = 1
    if limit < 1: limit = 10
    skip = (page - 1) * limit
    return skip, limit

def pager(total, page, limit):
    pages = total // limit + (1 if total % limit else 0)
    return {
        "page": page,
        "limit": limit,
        "total": total,
        "pages": pages
    }
