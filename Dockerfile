FROM python:3.13-slim

# Empêche Python d'écrire des fichiers .pyc et force l'affichage immédiat des logs
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /code

# Dépendances avant le code : la couche pip reste en cache tant que requirements.txt ne change pas
COPY requirements.txt .
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# Code applicatif
COPY ./app /code/app

# Utilisateur non privilégié (OpenShift refuse root par défaut)
RUN adduser --disabled-password --gecos "" appuser && chown -R appuser /code
USER appuser

EXPOSE 8000

CMD ["uvicorn", "app.mainn:app", "--host", "0.0.0.0", "--port", "8000"]
