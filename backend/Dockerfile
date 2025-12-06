FROM python:3.11-slim
LABEL authors="user"
# set working dir
WORKDIR /app

# install system deps for psycopg2 & build (kept minimal)
RUN apt-get update && apt-get install -y build-essential libpq-dev --no-install-recommends \
    && rm -rf /var/lib/apt/lists/*

# copy and install python deps
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# copy application code into a proper Python package folder
COPY . /app/backend

# set PYTHONPATH so Python can import the backend package
ENV PYTHONPATH=/app

# expose port
EXPOSE 8000

# start uvicorn
CMD ["uvicorn", "backend.main:app", "--host", "0.0.0.0", "--port", "8000", "--reload"]