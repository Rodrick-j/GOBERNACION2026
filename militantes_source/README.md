# Jach'a Oruro - Sistema de Empadronamiento Biométrico

Sistema profesional de registro de militantes para el partido político Jach'a Oruro, campaña electoral 2026.

## 🚀 Características

- ✅ Registro en 3 pasos con validación completa
- 📸 Captura biométrica (fotografía, huella simulada, firma digital)
- 📍 Geolocalización GPS integrada
- 🔒 Protección de datos según Ley 1096 de Bolivia
- 🚫 Prevención de registros duplicados por C.I.
- 📱 Progressive Web App (PWA) - Instalable en móviles
- 🔥 Backend Firebase (Firestore, Storage, Auth)
- 📊 Panel administrativo con exportación CSV

## 📋 Requisitos Previos

- Node.js 18+ 
- npm o yarn
- Cuenta de Firebase

## 🛠️ Instalación

1. **Clonar o descargar el proyecto**

2. **Instalar dependencias**
```bash
npm install
```

3. **Configurar Firebase**

   a. Crear un proyecto en [Firebase Console](https://console.firebase.google.com/)
   
   b. Activar Firestore Database, Storage y Authentication
   
   c. Copiar `.env.example` a `.env.local`
   
   d. Completar las credenciales de Firebase en `.env.local`

4. **Desplegar reglas de seguridad**
```bash
# Instalar Firebase CLI si no tienes
npm install -g firebase-tools

# Login a Firebase
firebase login

# Inicializar Firebase en el proyecto
firebase init firestore
firebase init storage

# Desplegar reglas
firebase deploy --only firestore:rules
firebase deploy --only storage:rules
```

5. **Crear usuario administrador**
   - En Firebase Console > Authentication
   - Agregar usuario con email: juanrodrigoflores@example.com
   - Cambiar el email en `firestore.rules` si usas otro

## 🚀 Ejecución

### Modo Desarrollo
```bash
npm run dev
```
Abre [http://localhost:3000](http://localhost:3000)

### Producción
```bash
npm run build
npm start
```

## 📱 Instalar como PWA

1. Abrir la app en navegador móvil (Chrome/Safari)
2. Buscar opción "Agregar a pantalla de inicio"
3. La app se instalará como aplicación nativa

## 🗂️ Estructura del Proyecto

```
militantes/
├── app/
│   ├── admin/          # Panel administrativo
│   ├── registro/       # Página de registro
│   ├── layout.tsx      # Layout principal
│   ├── page.tsx        # Página de inicio
│   └── globals.css     # Estilos globales
├── components/
│   ├── biometric/      # Componentes biométricos
│   │   ├── CameraCapture.tsx
│   │   ├── FingerprintSimulator.tsx
│   │   └── SignaturePad.tsx
│   ├── steps/          # Pasos del registro
│   │   ├── Step1Identity.tsx
│   │   ├── Step2Location.tsx
│   │   └── Step3Biometric.tsx
│   ├── ui/             # Componentes UI reutilizables
│   │   ├── Button.tsx
│   │   ├── Input.tsx
│   │   ├── Select.tsx
│   │   └── Alert.tsx
│   └── RegistrationStepper.tsx
├── lib/
│   ├── firebase.ts             # Configuración Firebase
│   ├── firestore-schema.ts     # Schemas TypeScript
│   ├── duplicate-checker.ts    # Validación duplicados
│   └── geolocation.ts          # Utilidad GPS
├── public/
│   ├── manifest.json   # PWA manifest
│   └── sw.js          # Service Worker
└── firestore.rules    # Reglas de seguridad

## 🔐 Seguridad

- **Escritura pública**: Cualquiera puede registrarse (crear documento)
- **Lectura restringida**: Solo el administrador puede ver/exportar datos
- **Validación**: Campos obligatorios validados en reglas de Firestore
- **Storage**: Fotos limitadas a 5MB, solo imágenes

## 📊 Panel Administrativo

Acceder en `/admin`

**Funciones:**
- Ver total de militantes
- Filtrar registros del día
- Exportar datos a CSV
- Visualizar tabla completa

**Credenciales:**
- Email: configurado en Firebase Auth
- Contraseña: la que hayas definido

## 🌐 Despliegue

### Vercel (Recomendado)
```bash
npm install -g vercel
vercel
```

### Otros hosting
- Netlify
- Firebase Hosting
- Railway
- Render

## 📝 Datos Capturados

**Paso 1 - Identidad Legal:**
- Nombre completo
- Cédula de Identidad + Extensión
- Fecha de nacimiento (validación 18+)

**Paso 2 - Ubicación Electoral:**
- Email
- Domicilio
- Coordenadas GPS (lat/lng)
- Circunscripción
- Distrito

**Paso 3 - Biometría:**
- Fotografía (almacenada en Firebase Storage)
- Huella digital (simulación UI)
- Firma digital (canvas base64)
- Consentimiento Ley 1096

## 🛡️ Cumplimiento Legal

El sistema incluye:
- Consentimiento explícito de protección de datos
- Referencia a Ley 1096 de Bolivia
- Almacenamiento seguro en Firebase
- Acceso restringido a administrador autorizado

## 🤝 Soporte

Desarrollado para la campaña de **Edgar Sánchez** y **Marcelo Medina**  
Jach'a Oruro 2026

---

© 2026 Jach'a Oruro - Sistema Oficial de Registro de Militantes
```
