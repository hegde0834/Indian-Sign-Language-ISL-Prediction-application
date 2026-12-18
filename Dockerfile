FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PORT=7860

WORKDIR /app

# System libraries required by OpenCV and MediaPipe
RUN apt-get update && apt-get install -y --no-install-recommends \
    libgl1 \
    libglib2.0-0 \
    libgomp1 \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY web_app.py config.py features.py sentence.py speech.py ./
COPY models/ ./models/
COPY data/isl_letters.json data/isl_phrases.json data/words.txt ./data/
COPY assets/ ./assets/
COPY index.html predict.html quiz.html lessons.html ./
COPY style.css quiz.css lessons.css ./
COPY script.js predict.js quiz.js lessons.js ./

RUN mkdir -p cache

CMD ["sh", "-c", "exec gunicorn --bind :$PORT --workers 1 --threads 8 --timeout 0 web_app:app"]
