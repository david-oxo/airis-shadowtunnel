import RPi.GPIO as GPIO
import os, subprocess, time, qrcode
from PIL import Image, ImageDraw, ImageFont

# Configuración Botón Pánico (GPIO 26)
def panic(channel):
    subprocess.run("docker-compose up -d --build airis-client", shell=True)

GPIO.setmode(GPIO.BCM)
GPIO.setup(26, GPIO.IN, pull_up_down=GPIO.PUD_UP)
GPIO.add_event_detect(26, GPIO.FALLING, callback=panic, bouncetime=5000)

print("Gestor de Hardware Iniciado. Esperando eventos...")
while True:
    time.sleep(10)
    # Lógica de e-Paper placeholder para evitar errores si no hay hardware
