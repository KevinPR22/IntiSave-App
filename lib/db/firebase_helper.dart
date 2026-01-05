// firestore_helper.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreHelper {
  static final FirestoreHelper instance = FirestoreHelper._init();
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  FirestoreHelper._init() {
    // persistencia offline
    _db.settings = const Settings(persistenceEnabled: true);
  }

  // Helper para obtener el UID del usuario actual
  String? get _userId => _auth.currentUser?.uid;

  // ================================
  // MÉTODOS PARA USUARIOS
  // ================================

  // Se llama cuando un nuevo usuario se registra
  Future<void> insertUsuario(User user, String nombre) async {
    await _db.collection('usuarios').doc(user.uid).set({
      'nombre': nombre,
      'correo': user.email,
      'fecha_creacion': Timestamp.now(),
      // El saldo ya no se guarda aquí, se calcula dinámicamente
    });
  }

  Future<Map<String, dynamic>?> getUsuario() async {
    if (_userId == null) return null;
    final doc = await _db.collection('usuarios').doc(_userId).get();
    return doc.data();
  }

  Future<String?> getNombreUsuario() async {
    final usuario = await getUsuario();
    return usuario?['nombre'];
  }

  // El método updateSaldo ya no es necesario

  // ================================
  // MÉTODOS PARA AHORROS (INGRESOS/GASTOS)
  // ================================

  Future<void> registrarAhorro(
      String tipo, String categoria, double monto, String descripcion) async {
    if (_userId == null) return;
    await _db
        .collection('usuarios')
        .doc(_userId)
        .collection('ahorros')
        .add({
      'tipo': tipo,
      'categoria': categoria,
      'monto': monto,
      'descripcion': descripcion,
      'fecha': Timestamp.now(),
    });
  }

  Future<List<Map<String, dynamic>>> queryAllAhorros() async {
    if (_userId == null) return [];
    final snapshot = await _db
        .collection('usuarios')
        .doc(_userId)
        .collection('ahorros')
        .orderBy('fecha', descending: true)
        .get();
    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  Future<double> getTotalIngresos() async {
    if (_userId == null) return 0.0;
    final snapshot = await _db
        .collection('usuarios')
        .doc(_userId)
        .collection('ahorros')
        .where('tipo', isEqualTo: 'Ingreso')
        .get();

    double total = 0.0;
    for (var doc in snapshot.docs) {
      total += (doc.data()['monto'] as num).toDouble();
    }
    return total;
  }

  Future<double> getTotalGastos() async {
    if (_userId == null) return 0.0;
    final snapshot = await _db
        .collection('usuarios')
        .doc(_userId)
        .collection('ahorros')
        .where('tipo', isEqualTo: 'Gasto')
        .get();

    double total = 0.0;
    for (var doc in snapshot.docs) {
      total += (doc.data()['monto'] as num).toDouble();
    }
    return total;
  }

  Future<List<Map<String, dynamic>>> getUltimosMovimientos() async {
    if (_userId == null) return [];
    final snapshot = await _db
        .collection('usuarios')
        .doc(_userId)
        .collection('ahorros')
        .orderBy('fecha', descending: true)
        .limit(5)
        .get();
    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  Future<List<Map<String, dynamic>>> getGastosPorCategoria() async {
    if (_userId == null) return [];
    final snapshot = await _db
        .collection('usuarios')
        .doc(_userId)
        .collection('ahorros')
        .where('tipo', isEqualTo: 'Gasto')
        .get();

    Map<String, double> categoriaMap = {};
    for (var doc in snapshot.docs) {
      final data = doc.data();
      final categoria = data['categoria'] as String;
      final monto = (data['monto'] as num).toDouble();
      categoriaMap.update(categoria, (value) => value + monto,
          ifAbsent: () => monto);
    }

    return categoriaMap.entries.map((e) => {'categoria': e.key, 'total': e.value}).toList();
  }
  // firestore_helper.dart -> Añade estos métodos dentro de la clase

  // ======================================
  // MÉTODOS PARA AHORRO COMPARTIDO
  // ======================================

  // 1. Crear un nuevo grupo de ahorro
  Future<String> crearGrupoAhorro(String nombre, double meta) async {
    if (_userId == null) throw Exception("Usuario no autenticado");
    final usuario = await getUsuario();
    final nombreUsuario = usuario?['nombre'] ?? 'Usuario';

    final grupoDoc = await _db.collection('gruposAhorro').add({
      'nombre': nombre,
      'meta': meta,
      'saldoActual': 0.0,
      'creadorUid': _userId,
      'miembros': [_userId], // El creador es el primer miembro
      'fechaCreacion': Timestamp.now(),
    });

    return grupoDoc.id; // Devuelve el ID del nuevo grupo
  }

  // 2. Enviar una invitación a un usuario por correo
  Future<void> enviarInvitacion(String grupoId, String nombreGrupo, String correoDestinatario) async {
    if (_userId == null) throw Exception("Usuario no autenticado");
    final usuario = await getUsuario();
    final nombreRemitente = usuario?['nombre'] ?? 'Alguien';

    await _db.collection('invitaciones').add({
      'grupoId': grupoId,
      'nombreGrupo': nombreGrupo,
      'remitenteUid': _userId,
      'remitenteNombre': nombreRemitente,
      'destinatarioCorreo': correoDestinatario.trim().toLowerCase(),
      'estado': 'pendiente',
    });
  }

  // 3. Obtener los grupos a los que pertenece el usuario (¡en tiempo real!)
  Stream<QuerySnapshot> getMisGruposAhorro() {
    if (_userId == null) return const Stream.empty();
    return _db
        .collection('gruposAhorro')
        .where('miembros', arrayContains: _userId)
        .snapshots();
  }

  // 4. Obtener las invitaciones pendientes para el usuario (¡en tiempo real!)
  Stream<QuerySnapshot> getMisInvitaciones() {
    final userEmail = _auth.currentUser?.email;
    if (userEmail == null) return const Stream.empty();
    return _db
        .collection('invitaciones')
        .where('destinatarioCorreo', isEqualTo: userEmail)
        .where('estado', isEqualTo: 'pendiente')
        .snapshots();
  }

  // 5. Aceptar una invitación
  Future<void> aceptarInvitacion(String invitacionId, String grupoId) async {
    if (_userId == null) throw Exception("Usuario no autenticado");

    // Añadir al usuario al array de miembros del grupo
    await _db.collection('gruposAhorro').doc(grupoId).update({
      'miembros': FieldValue.arrayUnion([_userId]),
    });

    // Actualizar el estado de la invitación
    await _db.collection('invitaciones').doc(invitacionId).update({
      'estado': 'aceptada',
    });
  }

  // 6. Rechazar una invitación
  Future<void> rechazarInvitacion(String invitacionId) async {
    await _db.collection('invitaciones').doc(invitacionId).update({
      'estado': 'rechazada',
    });
  }

  // 7. Agregar un ahorro a un grupo (simulado)
  Future<void> agregarAhorroGrupo(String grupoId, double monto) async {
    if (_userId == null) throw Exception("Usuario no autenticado");
    final usuario = await getUsuario();
    final nombreUsuario = usuario?['nombre'] ?? 'Usuario';

    final grupoRef = _db.collection('gruposAhorro').doc(grupoId);

    // Usamos una transacción para asegurar consistencia
    await _db.runTransaction((transaction) async {
      // 1. Registrar la transacción individual
      final transaccionRef = grupoRef.collection('transacciones').doc();
      transaction.set(transaccionRef, {
        'monto': monto,
        'usuarioUid': _userId,
        'usuarioNombre': nombreUsuario,
        'fecha': Timestamp.now(),
      });

      // 2. Actualizar el saldo total del grupo de forma atómica
      transaction.update(grupoRef, {
        'saldoActual': FieldValue.increment(monto),
      });
    });
  }
  // 8. Obtener los detalles de UN grupo específico (en tiempo real)
  Stream<DocumentSnapshot> getGrupoDetalleStream(String grupoId) {
    return _db.collection('gruposAhorro').doc(grupoId).snapshots();
  }

  // 9. Obtener las transacciones de UN grupo específico (en tiempo real)
  Stream<QuerySnapshot> getGrupoTransaccionesStream(String grupoId) {
    return _db
        .collection('gruposAhorro')
        .doc(grupoId)
        .collection('transacciones')
        .orderBy('fecha', descending: true)
        .snapshots();
  }
  // Devuelve un Stream de todos los ahorros para actualizaciones en tiempo real
  Stream<QuerySnapshot> getAhorrosStream() {
    if (_userId == null) return const Stream.empty();
    return _db
        .collection('usuarios')
        .doc(_userId)
        .collection('ahorros')
        .orderBy('fecha', descending: true)
        .snapshots(); // La única diferencia es snapshots()
  }
}