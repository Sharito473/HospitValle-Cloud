#!/bin/bash
# Crea únicamente las 2 VM mínimas de la UCE con 384 MiB 
set -e

MEMORIA_MB=${MEMORIA_MB:-384}
IMAGENES=/var/lib/libvirt/images
BASE=$IMAGENES/ubuntu-24.04-base.img
URL=https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img
LISTA="vm-uce-monitoreo-01 vm-uce-monitoreo-02"

# 1) Descargar la imagen base de Ubuntu 
if [ ! -f "$BASE" ]; then
  echo ">> Descargando la imagen base de Ubuntu (unos 600 MB)..."
  sudo wget -O "$BASE" "$URL"
fi

# 2) Elegir el modo de virtualización: KVM si está disponible, si no QEMU
if [ -e /dev/kvm ]; then
  TIPO=kvm
else
  TIPO=qemu
  echo ">> AVISO: no hay /dev/kvm. Se usará emulación por software (--virt-type qemu)."
fi

# 3) Crear los discos qcow2 apoyados en la imagen base y las VM
for VM in $LISTA; do
  DISCO=$IMAGENES/$VM.qcow2
  if [ ! -f "$DISCO" ]; then
    sudo qemu-img create -f qcow2 -F qcow2 -b "$BASE" "$DISCO" 10G
  fi
  sudo virt-install --name "$VM" --memory "$MEMORIA_MB" --vcpus 1 \
    --disk path="$DISCO",format=qcow2,bus=virtio \
    --import --os-variant generic --network none \
    --graphics none --noautoconsole --virt-type "$TIPO"
done

echo ">> Listo. Revisa con:  sudo virsh list --all"