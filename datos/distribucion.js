/* =====================================================================
   MAPA DE DISTRIBUCIÓN - datos
   ---------------------------------------------------------------------
   NO EDITES ESTE ARCHIVO A MANO.
   Los datos se cambian en el Excel  datos/distribucion.xlsx  y después
   se hace doble clic en  datos/Actualizar mapa de distribucion.bat ,
   que vuelve a escribir este archivo.
   ===================================================================== */
window.DISTRIBUCION = {
  "textos": {
    "sello": "Servicio a medida",
    "antetitulo": "Red de distribución",
    "titulo": "Llegamos a todo el país",
    "bajada": "Una red propia que une nuestros centros logísticos y una red de socios estratégicos que extiende la cobertura a cada región, con tiempos de entrega definidos.",
    "flujoTitulo": "Esquema de servicio",
    "flujoBajada": "El servicio logístico LTL contempla consolidación, transporte y distribución de repuestos y accesorios para todo el territorio nacional.",
    "flujoNota": "*Se consideró tal servicio logístico teniendo en cuenta que las cargas estarán identificadas por destino.",
    "aereoNombre": "Urgentes aéreos",
    "flujoOrigenNota": "Relación kg m3: 70 kg x m3"
  },
  "bases": [
    { "nombre": "Córdoba", "provincia": "Córdoba", "lat": -31.4135, "lon": -64.1811, "detalle": "Administración central y centro logístico", "centro": "CD P&A" },
    { "nombre": "Rosario", "provincia": "Santa Fe", "lat": -32.9468, "lon": -60.6393, "detalle": "Centro logístico", "centro": "CD Cargo Rosario" },
    { "nombre": "Buenos Aires", "provincia": "Buenos Aires", "lat": -34.4553, "lon": -58.6522, "detalle": "Centros logísticos Pacheco y Benavídez", "centro": "CD FORD" }
  ],
  "entreBases": [
    { "desde": "Buenos Aires", "hasta": "Rosario", "idaYVuelta": false },
    { "desde": "Buenos Aires", "hasta": "Córdoba", "idaYVuelta": false }
  ],
  "destinos": [
    { "ciudad": "Jesús María", "provincia": "Córdoba", "lat": -30.9815, "lon": -64.0943, "desde": "Córdoba", "tipo": "propio" },
    { "ciudad": "Río Cuarto", "provincia": "Córdoba", "lat": -33.1307, "lon": -64.3499, "desde": "Córdoba", "tipo": "propio" },
    { "ciudad": "Santa Fe", "provincia": "Santa Fe", "lat": -31.6333, "lon": -60.7, "desde": "Rosario", "tipo": "propio" },
    { "ciudad": "Rafaela", "provincia": "Santa Fe", "lat": -31.2503, "lon": -61.4867, "desde": "Rosario", "tipo": "propio" },
    { "ciudad": "Interior de Santa Fe", "provincia": "Santa Fe", "lat": -33.7456, "lon": -61.9688, "desde": "Rosario", "tipo": "propio" },
    { "ciudad": "Paraná", "provincia": "Entre Ríos", "lat": -31.7319, "lon": -60.5238, "desde": "Rosario", "tipo": "propio" },
    { "ciudad": "La Plata", "provincia": "Buenos Aires", "lat": -34.9205, "lon": -57.9536, "desde": "Buenos Aires", "tipo": "propio" },
    { "ciudad": "Interior de Entre Ríos", "provincia": "Entre Ríos", "lat": -31.3929, "lon": -58.0209, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "Posadas", "provincia": "Misiones", "lat": -27.3671, "lon": -55.8961, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "Mar del Plata", "provincia": "Buenos Aires", "lat": -38.0055, "lon": -57.5426, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "Bahía Blanca", "provincia": "Buenos Aires", "lat": -38.7196, "lon": -62.2724, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "Santa Rosa", "provincia": "La Pampa", "lat": -36.6167, "lon": -64.2833, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "Pcia. Roque Sáenz Peña", "provincia": "Chaco", "lat": -26.7852, "lon": -60.4388, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "Corrientes", "provincia": "Corrientes", "lat": -27.4692, "lon": -58.8306, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "Formosa", "provincia": "Formosa", "lat": -26.1775, "lon": -58.1781, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "Viedma", "provincia": "Río Negro", "lat": -40.8135, "lon": -62.9967, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "San Carlos de Bariloche", "provincia": "Río Negro", "lat": -41.1335, "lon": -71.3103, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "Trelew", "provincia": "Chubut", "lat": -43.2489, "lon": -65.3051, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "Comodoro Rivadavia", "provincia": "Chubut", "lat": -45.8641, "lon": -67.4966, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "Río Gallegos", "provincia": "Santa Cruz", "lat": -51.623, "lon": -69.2168, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "Ushuaia", "provincia": "Tierra del Fuego", "lat": -54.8019, "lon": -68.303, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "Neuquén", "provincia": "Neuquén", "lat": -38.9516, "lon": -68.0591, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "San Miguel de Tucumán", "provincia": "Tucumán", "lat": -26.8083, "lon": -65.2176, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "Santiago del Estero", "provincia": "Santiago del Estero", "lat": -27.7951, "lon": -64.2615, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "Salta", "provincia": "Salta", "lat": -24.7829, "lon": -65.4232, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "San Salvador de Jujuy", "provincia": "Jujuy", "lat": -24.1858, "lon": -65.2995, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "La Rioja", "provincia": "La Rioja", "lat": -29.4131, "lon": -66.8558, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "San Fernando del Valle de Catamarca", "provincia": "Catamarca", "lat": -28.4696, "lon": -65.7795, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "Mendoza", "provincia": "Mendoza", "lat": -32.8895, "lon": -68.8458, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "San Juan", "provincia": "San Juan", "lat": -31.5375, "lon": -68.5364, "desde": "Buenos Aires", "tipo": "redespacho" },
    { "ciudad": "San Luis", "provincia": "San Luis", "lat": -33.3017, "lon": -66.3378, "desde": "Buenos Aires", "tipo": "redespacho" }
  ],
  "regiones": [
    { "nombre": "Centro", "desde": 24, "hasta": 48, "color": "#8C8E96" },
    { "nombre": "NOA", "desde": 48, "hasta": 72, "color": "#F4A127" },
    { "nombre": "Cuyo", "desde": 24, "hasta": 48, "color": "#C9654A" },
    { "nombre": "NEA", "desde": 24, "hasta": 48, "color": "#4C956C" },
    { "nombre": "Patagonia", "desde": 72, "hasta": 144, "color": "#759AAB" }
  ],
  "provincias": [
    { "nombre": "Buenos Aires", "region": "Centro" },
    { "nombre": "Córdoba", "region": "Centro" },
    { "nombre": "Santa Fe", "region": "Centro" },
    { "nombre": "La Pampa", "region": "Centro" },
    { "nombre": "Jujuy", "region": "NOA" },
    { "nombre": "Salta", "region": "NOA" },
    { "nombre": "Tucumán", "region": "NOA" },
    { "nombre": "Catamarca", "region": "NOA" },
    { "nombre": "Santiago del Estero", "region": "NOA" },
    { "nombre": "Mendoza", "region": "Cuyo" },
    { "nombre": "San Juan", "region": "Cuyo" },
    { "nombre": "San Luis", "region": "Cuyo" },
    { "nombre": "La Rioja", "region": "Cuyo" },
    { "nombre": "Entre Ríos", "region": "NEA" },
    { "nombre": "Formosa", "region": "NEA" },
    { "nombre": "Chaco", "region": "NEA" },
    { "nombre": "Corrientes", "region": "NEA" },
    { "nombre": "Misiones", "region": "NEA" },
    { "nombre": "Neuquén", "region": "Patagonia" },
    { "nombre": "Río Negro", "region": "Patagonia" },
    { "nombre": "Chubut", "region": "Patagonia" },
    { "nombre": "Santa Cruz", "region": "Patagonia" },
    { "nombre": "Tierra del Fuego", "region": "Patagonia" }
  ],
  "flujos": [
    { "esquema": "Plaza Logística", "desde": "Buenos Aires", "pasaPor": "", "llegaA": "AMBA, GBA, CABA, Int. Bs. As.", "provincias": ["Buenos Aires"] },
    { "esquema": "Plaza Logística", "desde": "Buenos Aires", "pasaPor": "Rosario", "llegaA": "Santa Fe, Int. Santa Fe, Int. Entre Ríos", "provincias": ["Santa Fe", "Entre Ríos"] },
    { "esquema": "Plaza Logística", "desde": "Buenos Aires", "pasaPor": "Córdoba", "llegaA": "Córdoba Capital, Córdoba Int.", "provincias": ["Córdoba"] },
    { "esquema": "Socios estratégicos Bs. As.", "desde": "Buenos Aires", "pasaPor": "Socio estratégico", "llegaA": "Entre Ríos, Interior Bs. As.", "provincias": ["Entre Ríos", "Buenos Aires"] },
    { "esquema": "Socios estratégicos Bs. As.", "desde": "Buenos Aires", "pasaPor": "Socio estratégico", "llegaA": "Misiones", "provincias": ["Misiones"] },
    { "esquema": "Socios estratégicos Bs. As.", "desde": "Buenos Aires", "pasaPor": "Socio estratégico", "llegaA": "Int. Bs. As.", "provincias": ["Buenos Aires"] },
    { "esquema": "Socios estratégicos Bs. As.", "desde": "Buenos Aires", "pasaPor": "Socio estratégico", "llegaA": "La Pampa", "provincias": ["La Pampa"] },
    { "esquema": "Socios estratégicos Bs. As.", "desde": "Buenos Aires", "pasaPor": "Socio estratégico", "llegaA": "Chaco, Corrientes, Formosa", "provincias": ["Chaco", "Corrientes", "Formosa"] },
    { "esquema": "Socios estratégicos Bs. As.", "desde": "Buenos Aires", "pasaPor": "Socio estratégico", "llegaA": "Río Negro, Santa Cruz, Tierra del Fuego, Chubut", "provincias": ["Río Negro", "Santa Cruz", "Tierra del Fuego", "Chubut"] },
    { "esquema": "Socios estratégicos Bs. As.", "desde": "Buenos Aires", "pasaPor": "Socio estratégico", "llegaA": "Neuquén", "provincias": ["Neuquén"] },
    { "esquema": "Socios estratégicos Bs. As.", "desde": "Buenos Aires", "pasaPor": "Socio estratégico", "llegaA": "Tucumán, Sgo. del Estero, Salta, Jujuy, La Rioja y Catamarca", "provincias": ["Tucumán", "Santiago del Estero", "Salta", "Jujuy", "La Rioja", "Catamarca"] },
    { "esquema": "Socios estratégicos Bs. As.", "desde": "Buenos Aires", "pasaPor": "Socio estratégico", "llegaA": "Mendoza, San Juan y San Luis", "provincias": ["Mendoza", "San Juan", "San Luis"] },
    { "esquema": "Urgentes aéreos", "desde": "Buenos Aires", "pasaPor": "Aeropuerto", "llegaA": "Tierra del Fuego, Santa Cruz, Río Negro y Chubut", "provincias": ["Tierra del Fuego", "Santa Cruz", "Río Negro", "Chubut"] }
  ],
  "aereos": [
    { "provincia": "Santa Cruz", "ciudad": "", "desde": "Buenos Aires", "horas": 48 },
    { "provincia": "Chubut", "ciudad": "", "desde": "Buenos Aires", "horas": 48 },
    { "provincia": "Río Negro", "ciudad": "", "desde": "Buenos Aires", "horas": 48 },
    { "provincia": "Tierra del Fuego", "ciudad": "", "desde": "Buenos Aires", "horas": 48 }
  ]
};
