# Imagen base liviana 
FROM python:3.11-slim

WORKDIR /app

# Primero las dependencias (así Docker reutiliza esta capa si solo cambia el código)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Después el código del microservicio
COPY app.py .

# Buena práctica de seguridad: no correr como administrador (root)
RUN useradd --create-home appuser
USER appuser

# El servicio escucha en el puerto interno 5000
EXPOSE 5000

CMD ["python", "app.py"]
