/*
 * API DE INVENTARIO DE FRUTAS (Node.js + Express)
 *
 * ======================================================
 * VERSIÓN SÚPER-INTELIGENTE:
 * - La ruta CREATE (POST) ahora es "inteligente".
 * - Construye la 'imagenURL' automáticamente usando
 * el 'nombre' de la fruta que recibe.
 * Ej: "Pera" -> "assets/pera.png"
 * ======================================================
 */

const express = require('express');
const cors = require('cors');
const app = express();
const port = 3000;

app.use(cors());
app.use(express.json());

// --- Base de Datos en Memoria (Simulación) ---
let frutas = [
  {
    id: "1",
    nombre: "Manzana",
    imagenURL: "assets/manzana.png",
    precio: 0.5,
    existencia: 100
  },
  {
    id: "2",
    nombre: "Banana",
    imagenURL: "assets/banana.png",
    precio: 0.3,
    existencia: 150
  },
  {
    id: "3",
    nombre: "Uvas",
    imagenURL: "assets/uvas.png",
    precio: 2.5,
    existencia: 50
  }
];

// --- RUTAS DEL CRUD ---

// CREATE (Crear nueva fruta)
app.post('/frutas', (req, res) => {
  // --- CAMBIO CLAVE ---
  // Nota que ya NO esperamos 'imagenURL' aquí
  const { nombre, precio, existencia } = req.body;

  // Validación: Campos básicos (ahora solo 3)
  if (!nombre || precio == null || existencia == null) {
    return res.status(400).json({ error: "Faltan campos (nombre, precio, existencia)." });
  }

  // Validación: No permitir existencias negativas al crear
  if (parseFloat(existencia) < 0) {
    return res.status(400).json({ error: "La existencia no puede ser negativa." });
  }

  // --- ¡¡ESTA ES LA MAGIA!! ---
  // 1. Convierte el nombre a minúsculas (ej: "Pera" -> "pera")
  // 2. (Extra) Reemplaza espacios por guiones bajos (ej: "Uva Verde" -> "uva_verde")
  const nombreArchivo = nombre.toLowerCase().replace(/ /g, '_');
  
  // 3. Construye la ruta de la imagen
  const imagenURL = `assets/${nombreArchivo}.png`;
  // (El resultado será "assets/pera.png" o "assets/uva_verde.png")
  // --- ¡¡FIN DE LA MAGIA!! ---

  const nuevaFruta = {
    id: (Date.now()).toString(), // ID único simple
    nombre,
    imagenURL: imagenURL, // ¡Asignamos la imagen inteligente!
    precio: parseFloat(precio),
    existencia: parseInt(existencia)
  };

  frutas.push(nuevaFruta);
  console.log("Fruta creada:", nuevaFruta);
  res.status(201).json(nuevaFruta); // 201: Creado
});

// READ (Listar todas las frutas)
app.get('/frutas', (req, res) => {
  res.json(frutas);
});

// READ (Obtener una fruta por ID)
app.get('/frutas/:id', (req, res) => {
  const { id } = req.params;
  const fruta = frutas.find(f => f.id === id);

  if (fruta) {
    res.json(fruta);
  } else {
    res.status(404).json({ error: "Fruta no encontrada." });
  }
});

// UPDATE (Actualizar una fruta por ID)
app.put('/frutas/:id', (req, res) => {
  const { id } = req.params;
  const { nombre, imagenURL, precio, existencia } = req.body;

  // Validación: No permitir existencias negativas al actualizar
  if (existencia != null && parseInt(existencia) < 0) {
    return res.status(400).json({ error: "La existencia no puede ser negativa." });
  }

  let frutaActualizada = null;
  frutas = frutas.map(f => {
    if (f.id === id) {
      // Actualiza solo los campos que se envían, o mantiene los anteriores
      f.nombre = nombre !== undefined ? nombre : f.nombre;
      f.imagenURL = imagenURL !== undefined ? imagenURL : f.imagenURL;
      f.precio = precio !== undefined ? parseFloat(precio) : f.precio;
      f.existencia = existencia !== undefined ? parseInt(existencia) : f.existencia;
      frutaActualizada = f;
    }
    return f;
  });

  if (frutaActualizada) {
    console.log("Fruta actualizada:", frutaActualizada);
    res.json(frutaActualizada);
  } else {
    res.status(404).json({ error: "Fruta no encontrada para actualizar." });
  }
});


// DELETE (Eliminar una fruta por ID)
app.delete('/frutas/:id', (req, res) => {
  const { id } = req.params;
  const index = frutas.findIndex(f => f.id === id);

  if (index !== -1) {
    frutas.splice(index, 1);
    console.log("Fruta eliminada. ID:", id);
    res.status(204).send(); // 204: Sin contenido (éxito)
  } else {
    res.status(404).json({ error: "Fruta no encontrada para eliminar." });
  }
});

// --- Iniciar el servidor ---
app.listen(port, () => {
  console.log(`Servidor de API de frutas corriendo en http://localhost:${port}`);
});