# Forensix Toolkit

**Forensix Toolkit** es una herramienta CLI para automatizar la instalación y gestión de herramientas de **forense digital (DFIR)** en entornos Linux.

---

## 🚀 Características

* Instalación modular por categorías
* Perfiles predefinidos (minimal, lab, full)
* Soporte para Debian, Ubuntu, Kali y Parrot OS
* Generación de reportes JSON
* Modo simulación (dry-run)
* Arquitectura extensible (modular)

---

## Instalación

```bash
git clone https://github.com/TU-USUARIO/forensix-toolkit.git
cd forensix-toolkit
chmod +x forensix.sh
sudo ./forensix.sh
```

---

## Uso

### Instalar módulo específico

```bash
sudo ./forensix.sh install memory
```

### Instalar perfil completo

```bash
sudo ./forensix.sh profile full
```

### Simular instalación

```bash
sudo ./forensix.sh --dry-run
```

---

## Casos de uso

### Análisis de memoria

```bash
volatility3 -f memoria.raw windows.pslist
```

### Análisis de red

```bash
tcpdump -r captura.pcap
```

### Recuperación de archivos

```bash
photorec
```

---

##Tecnologías

* Bash
* Linux (Debian-based)
* Volatility 3
* Sleuthkit
* Wireshark

---

## Disclaimer

Este proyecto es solo para fines educativos y profesionales en ciberseguridad.

---

## Licencia

MIT License
