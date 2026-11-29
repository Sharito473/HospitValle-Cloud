"""Microservicio de demostración de HospitValle-Cloud"""
import math
import os
import socket
import time

from flask import Flask, jsonify, request

app = Flask(__name__)
SERVICIO = os.getenv("SERVICE_NAME", "servicio-demo")


@app.route("/")
def raiz():
    # Muestra qué servicio responde, en qué pod (contenedor) y en qué nodo (VM)
    return jsonify(
        servicio=SERVICIO,
        pod=os.getenv("POD_NAME", socket.gethostname()),
        nodo=os.getenv("NODE_NAME", "(fuera de Kubernetes)"),
        version="1.0",
    )


@app.route("/health")
def health():
    # Lo usan Kubernetes (probes) y Docker para saber si el servicio está sano
    return jsonify(estado="ok")


@app.route("/carga")
def carga():
    # Gasta CPU a propósito durante unos segundos, para ver los límites (cgroups) en acción
    segundos = min(float(request.args.get("segundos", 5)), 30)
    fin = time.time() + segundos
    operaciones = 0
    while time.time() < fin:
        math.sqrt(operaciones)
        operaciones += 1
    return jsonify(servicio=SERVICIO, segundos=segundos, operaciones=operaciones)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
