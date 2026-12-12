FROM python:3.12-slim
WORKDIR /project
COPY app/requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt
COPY app ./app
COPY cypher ./cypher
COPY data/clean ./data/clean
COPY data/synthetic ./data/synthetic
ENV PORT=5000
EXPOSE 5000
CMD ["gunicorn","--chdir","app","--bind","0.0.0.0:5000","--workers","1","--threads","4","--timeout","180","app:app"]
