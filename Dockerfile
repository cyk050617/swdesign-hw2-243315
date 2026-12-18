FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py .
ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION}
# 기능 깃발 기본값은 꺼짐. docker run -e FEATURE_FLOOR=1 로 켠다.
ENV FEATURE_FLOOR=0
EXPOSE 8000
CMD ["gunicorn", "-b", "0.0.0.0:8000", "-w", "2", "app:app"]
