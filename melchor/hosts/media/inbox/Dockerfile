FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py organize.py inbox_mcp.py spanish.py .
COPY templates templates
USER 1000:1000
ENTRYPOINT ["python", "-u", "app.py"]
