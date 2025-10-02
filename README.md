# Gastos App

Una aplicación Flutter para la gestión de gastos e ingresos en español, diseñada específicamente para el mercado uruguayo.

## Características

### 📊 Gestión de Transacciones
- **Ingresos**: Registra tus ingresos con fecha, monto y motivo
- **Egresos**: Registra tus gastos con fecha, monto, motivo y estado de pago
- **Edición y Eliminación**: Modifica o elimina transacciones existentes
- **Marcar como Pagado**: Para egresos, puedes marcar si ya están pagados o no

### 🎨 Interfaz Intuitiva
- **Código de Colores**:
  - 🟢 Verde: Ingresos
  - 🔵 Azul: Egresos pagados
  - 🟡 Amarillo: Egresos no pagados
- **Diseño Moderno**: Interfaz limpia y fácil de usar
- **Navegación Intuitiva**: Fácil acceso a todas las funciones

### 📈 Resumen y Análisis
- **Resumen Mensual**: Ve el saldo actual, total de ingresos y egresos
- **Gráfico Diario**: Visualiza la evolución de tu saldo día a día
- **Historial Completo**: Navega por todas tus transacciones con filtros

### 📅 Filtros y Búsqueda
- **Rango de Fechas**: Selecciona períodos específicos para analizar
- **Filtros por Tipo**: Ve solo ingresos, egresos, pagados o no pagados
- **Búsqueda Rápida**: Encuentra transacciones específicas fácilmente

### 💾 Base de Datos y Exportación
- **SQLite**: Almacenamiento local seguro y rápido
- **Exportación**: Comparte tu base de datos para respaldo o análisis
- **Sincronización**: Los datos se guardan automáticamente

### 💰 Moneda Uruguaya
- **UYU**: Formato de moneda específico para Uruguay
- **Formato Local**: Fechas y números en formato uruguayo

## Instalación

### Prerrequisitos
- Flutter SDK (versión 3.8.1 o superior)
- Android Studio o VS Code
- Dispositivo Android o emulador

### Pasos de Instalación

1. **Clona el repositorio**:
   ```bash
   git clone <repository-url>
   cd gastos-app
   ```

2. **Instala las dependencias**:
   ```bash
   flutter pub get
   ```

3. **Ejecuta la aplicación**:
   ```bash
   flutter run
   ```

## Uso

### Pantalla Principal
- **Resumen del Mes**: Ve tu saldo actual y totales
- **Gráfico Diario**: Observa la evolución de tus finanzas
- **Transacciones Recientes**: Acceso rápido a las últimas 5 transacciones
- **Navegación por Mes**: Cambia entre meses para ver diferentes períodos

### Agregar Transacciones
1. Toca el botón "+" (Floating Action Button)
2. Selecciona el tipo: Ingreso o Egreso
3. Elige la fecha
4. Ingresa el monto en UYU
5. Describe el motivo
6. Para egresos, marca si está pagado
7. Guarda la transacción

### Historial
1. Toca el ícono de historial en la barra superior
2. Selecciona el rango de fechas
3. Usa los filtros para encontrar transacciones específicas
4. Toca una transacción para editarla
5. Usa el botón de compartir para exportar la base de datos

## Estructura del Proyecto

```
lib/
├── main.dart                 # Punto de entrada de la aplicación
├── models/
│   └── transaccion.dart     # Modelo de datos para transacciones
├── database/
│   └── database_helper.dart # Manejo de la base de datos SQLite
├── screens/
│   ├── home_screen.dart     # Pantalla principal
│   └── history_screen.dart  # Pantalla de historial
├── widgets/
│   ├── transaction_card.dart      # Tarjeta de transacción
│   └── add_transaction_dialog.dart # Diálogo para agregar/editar
└── utils/
    ├── constants.dart       # Constantes y colores
    └── formatters.dart      # Formateo de datos
```

## Tecnologías Utilizadas

- **Flutter**: Framework de desarrollo móvil
- **SQLite**: Base de datos local
- **FL Chart**: Gráficos y visualizaciones
- **Google Fonts**: Tipografías
- **Share Plus**: Compartir archivos
- **Intl**: Internacionalización y formateo

## Características Técnicas

- **Arquitectura**: Patrón MVC con separación de responsabilidades
- **Base de Datos**: SQLite con operaciones CRUD completas
- **Estado**: Gestión de estado con StatefulWidget
- **Navegación**: Navegación entre pantallas con Navigator
- **Temas**: Tema personalizado con colores y estilos consistentes
- **Localización**: Soporte completo para español uruguayo

## Contribución

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## Licencia

Este proyecto está bajo la Licencia MIT. Ver el archivo `LICENSE` para más detalles.

## Contacto

Para preguntas o sugerencias, por favor abre un issue en el repositorio.

---

**Gastos App** - Gestiona tus finanzas de manera simple y efectiva 🇺🇾