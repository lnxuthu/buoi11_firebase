import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class Bai6ViDienTu extends StatefulWidget {
  const Bai6ViDienTu({super.key});

  @override
  State<Bai6ViDienTu> createState() => _Bai6ViDienTuState();
}

class _Bai6ViDienTuState extends State<Bai6ViDienTu> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final TextEditingController _hoTenController = TextEditingController();
  final TextEditingController _sdtController = TextEditingController();
  final TextEditingController _soTienController = TextEditingController();
  final TextEditingController _emailNhanController = TextEditingController();
  final TextEditingController _soTienChuyenController =
  TextEditingController();

  static const Duration _timeout = Duration(seconds: 12);

  bool _dangTai = true;
  bool _dangXuLy = false;

  int _cheDo = 0;
  int _khoangThongKe = 30;

  String _email = '';
  String _hoTen = '';
  String _sdt = '';
  double _soDu = 0;

  String? _thongBao;
  bool _laLoi = false;

  List<Map<String, dynamic>> _dsGiaoDich = [];

  CollectionReference<Map<String, dynamic>> get _usersRef {
    return _firestore.collection('vi_dien_tu_simple');
  }

  DocumentReference<Map<String, dynamic>> _userRef(String uid) {
    return _usersRef.doc(uid);
  }

  CollectionReference<Map<String, dynamic>> _giaoDichRef(String uid) {
    return _userRef(uid).collection('giao_dich');
  }

  @override
  void initState() {
    super.initState();
    _taiDuLieu(hienLoading: true);
  }

  @override
  void dispose() {
    _hoTenController.dispose();
    _sdtController.dispose();
    _soTienController.dispose();
    _emailNhanController.dispose();
    _soTienChuyenController.dispose();
    super.dispose();
  }

  Future<void> _taoHoSoNeuChuaCo(User user) async {
    final ref = _userRef(user.uid);
    final doc = await ref.get().timeout(_timeout);

    if (!doc.exists) {
      await ref.set({
        'uid': user.uid,
        'email': user.email ?? '',
        'emailTimKiem': (user.email ?? '').toLowerCase(),
        'hoTen': user.displayName ?? '',
        'soDienThoai': '',
        'soDu': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }).timeout(_timeout);
    } else {
      await ref.set({
        'uid': user.uid,
        'email': user.email ?? '',
        'emailTimKiem': (user.email ?? '').toLowerCase(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true)).timeout(_timeout);
    }
  }

  Future<void> _taiDuLieu({bool hienLoading = false}) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (!mounted) return;
      setState(() {
        _dangTai = false;
        _thongBao = 'Bạn cần đăng nhập trước khi dùng Bài 6.';
        _laLoi = true;
      });
      return;
    }

    if (hienLoading && mounted) {
      setState(() {
        _dangTai = true;
      });
    }

    try {
      await _taoHoSoNeuChuaCo(user);

      final userDoc = await _userRef(user.uid).get().timeout(_timeout);
      final userData = userDoc.data() ?? {};

      final giaoDichSnapshot = await _giaoDichRef(user.uid)
          .orderBy('createdAt', descending: true)
          .get()
          .timeout(_timeout);

      final ds = giaoDichSnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();

      if (!mounted) return;

      setState(() {
        _email = userData['email']?.toString() ?? user.email ?? '';
        _hoTen = userData['hoTen']?.toString() ?? '';
        _sdt = userData['soDienThoai']?.toString() ?? '';
        _soDu = userData['soDu'] is num
            ? (userData['soDu'] as num).toDouble()
            : 0;

        _hoTenController.text = _hoTen;
        _sdtController.text = _sdt;
        _dsGiaoDich = ds;
        _dangTai = false;
      });
    } on TimeoutException {
      if (!mounted) return;

      setState(() {
        _dangTai = false;
      });

      _datThongBao(
        'Kết nối Firestore quá lâu. Kiểm tra Internet máy ảo.',
        true,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _dangTai = false;
      });

      _datThongBao('Lỗi tải dữ liệu: $e', true);
    }
  }

  void _datThongBao(String noiDung, bool laLoi) {
    if (!mounted) return;

    setState(() {
      _thongBao = noiDung;
      _laLoi = laLoi;
    });
  }

  String _dinhDangTien(num soTien) {
    final text = soTien.toStringAsFixed(0);
    final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');

    return '${text.replaceAllMapped(reg, (match) => '${match[1]}.')} VNĐ';
  }

  double? _docSoTien(String text) {
    final cleaned = text.trim().replaceAll('.', '').replaceAll(',', '');
    return double.tryParse(cleaned);
  }

  Future<void> _luuHoSo() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _dangXuLy) return;

    setState(() {
      _dangXuLy = true;
    });

    try {
      await _userRef(user.uid).set({
        'uid': user.uid,
        'email': user.email ?? '',
        'emailTimKiem': (user.email ?? '').toLowerCase(),
        'hoTen': _hoTenController.text.trim(),
        'soDienThoai': _sdtController.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true)).timeout(_timeout);

      await _taiDuLieu();

      _datThongBao('Đã lưu profile.', false);
    } catch (e) {
      _datThongBao('Lỗi lưu profile: $e', true);
    } finally {
      if (mounted) {
        setState(() {
          _dangXuLy = false;
        });
      }
    }
  }

  Future<void> _napTien() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _dangXuLy) return;

    final soTien = _docSoTien(_soTienController.text);

    if (soTien == null || soTien <= 0) {
      _datThongBao('Vui lòng nhập số tiền nạp hợp lệ.', true);
      return;
    }

    setState(() {
      _dangXuLy = true;
    });

    try {
      await _taoHoSoNeuChuaCo(user);

      final batch = _firestore.batch();
      final userRef = _userRef(user.uid);
      final giaoDichRef = _giaoDichRef(user.uid).doc();

      batch.update(userRef, {
        'soDu': FieldValue.increment(soTien),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      batch.set(giaoDichRef, {
        'loai': 'nap_tien',
        'soTien': soTien,
        'moTa': 'Nạp tiền vào ví',
        'doiTacEmail': '',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await batch.commit().timeout(_timeout);

      _soTienController.clear();
      await _taiDuLieu();

      _datThongBao('Nạp tiền thành công.', false);
    } catch (e) {
      _datThongBao('Lỗi nạp tiền: $e', true);
    } finally {
      if (mounted) {
        setState(() {
          _dangXuLy = false;
        });
      }
    }
  }

  Future<void> _rutTien() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _dangXuLy) return;

    final soTien = _docSoTien(_soTienController.text);

    if (soTien == null || soTien <= 0) {
      _datThongBao('Vui lòng nhập số tiền rút hợp lệ.', true);
      return;
    }

    setState(() {
      _dangXuLy = true;
    });

    try {
      await _taoHoSoNeuChuaCo(user);

      final userRef = _userRef(user.uid);
      final userDoc = await userRef.get().timeout(_timeout);
      final data = userDoc.data() ?? {};

      final soDuHienTai = data['soDu'] is num
          ? (data['soDu'] as num).toDouble()
          : 0;

      if (soDuHienTai < soTien) {
        _datThongBao(
          'Số dư không đủ. Hiện có ${_dinhDangTien(soDuHienTai)}.',
          true,
        );
        return;
      }

      final batch = _firestore.batch();
      final giaoDichRef = _giaoDichRef(user.uid).doc();

      batch.update(userRef, {
        'soDu': FieldValue.increment(-soTien),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      batch.set(giaoDichRef, {
        'loai': 'rut_tien',
        'soTien': soTien,
        'moTa': 'Rút tiền khỏi ví',
        'doiTacEmail': '',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await batch.commit().timeout(_timeout);

      _soTienController.clear();
      await _taiDuLieu();

      _datThongBao('Rút tiền thành công.', false);
    } catch (e) {
      _datThongBao('Lỗi rút tiền: $e', true);
    } finally {
      if (mounted) {
        setState(() {
          _dangXuLy = false;
        });
      }
    }
  }

  Future<DocumentReference<Map<String, dynamic>>?> _timNguoiNhan(
      String email,
      ) async {
    final query = await _usersRef
        .where('emailTimKiem', isEqualTo: email.trim().toLowerCase())
        .limit(1)
        .get()
        .timeout(_timeout);

    if (query.docs.isEmpty) return null;

    return query.docs.first.reference;
  }

  Future<void> _chuyenTien() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _dangXuLy) return;

    final emailNhan = _emailNhanController.text.trim();
    final soTien = _docSoTien(_soTienChuyenController.text);

    if (emailNhan.isEmpty || !emailNhan.contains('@')) {
      _datThongBao('Email người nhận không hợp lệ.', true);
      return;
    }

    if (emailNhan.toLowerCase() == (user.email ?? '').toLowerCase()) {
      _datThongBao('Không thể chuyển cho chính mình.', true);
      return;
    }

    if (soTien == null || soTien <= 0) {
      _datThongBao('Số tiền chuyển không hợp lệ.', true);
      return;
    }

    setState(() {
      _dangXuLy = true;
    });

    try {
      await _taoHoSoNeuChuaCo(user);

      final receiverRef = await _timNguoiNhan(emailNhan);

      if (receiverRef == null) {
        _datThongBao(
          'Không tìm thấy người nhận. Người nhận cần vào Bài 6 ít nhất một lần.',
          true,
        );
        return;
      }

      final senderRef = _userRef(user.uid);
      final senderDoc = await senderRef.get().timeout(_timeout);
      final receiverDoc = await receiverRef.get().timeout(_timeout);

      final senderData = senderDoc.data() ?? {};
      final receiverData = receiverDoc.data() ?? {};

      final receiverUid = receiverData['uid']?.toString() ?? receiverRef.id;

      if (receiverUid == user.uid) {
        _datThongBao('Không thể chuyển cho chính mình.', true);
        return;
      }

      final senderBalance = senderData['soDu'] is num
          ? (senderData['soDu'] as num).toDouble()
          : 0;

      if (senderBalance < soTien) {
        _datThongBao(
          'Số dư không đủ. Hiện có ${_dinhDangTien(senderBalance)}.',
          true,
        );
        return;
      }

      final batch = _firestore.batch();

      final senderGiaoDichRef = senderRef.collection('giao_dich').doc();
      final receiverGiaoDichRef = receiverRef.collection('giao_dich').doc();

      batch.update(senderRef, {
        'soDu': FieldValue.increment(-soTien),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      batch.update(receiverRef, {
        'soDu': FieldValue.increment(soTien),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      batch.set(senderGiaoDichRef, {
        'loai': 'chuyen_di',
        'soTien': soTien,
        'moTa': 'Chuyển tiền cho $emailNhan',
        'doiTacEmail': emailNhan,
        'createdAt': FieldValue.serverTimestamp(),
      });

      batch.set(receiverGiaoDichRef, {
        'loai': 'chuyen_den',
        'soTien': soTien,
        'moTa': 'Nhận tiền từ ${user.email ?? ''}',
        'doiTacEmail': user.email ?? '',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await batch.commit().timeout(_timeout);

      _emailNhanController.clear();
      _soTienChuyenController.clear();

      await _taiDuLieu();

      _datThongBao('Chuyển khoản thành công.', false);
    } catch (e) {
      _datThongBao('Lỗi chuyển khoản: $e', true);
    } finally {
      if (mounted) {
        setState(() {
          _dangXuLy = false;
        });
      }
    }
  }

  String _tenLoai(String loai) {
    switch (loai) {
      case 'nap_tien':
        return 'Nạp tiền';
      case 'rut_tien':
        return 'Rút tiền';
      case 'chuyen_di':
        return 'Chuyển đi';
      case 'chuyen_den':
        return 'Chuyển đến';
      default:
        return loai;
    }
  }

  Color _mauLoai(String loai) {
    if (loai == 'nap_tien' || loai == 'chuyen_den') {
      return Colors.green;
    }

    return Colors.red;
  }

  IconData _iconLoai(String loai) {
    if (loai == 'nap_tien') return Icons.add_circle;
    if (loai == 'rut_tien') return Icons.remove_circle;
    if (loai == 'chuyen_di') return Icons.arrow_upward;
    if (loai == 'chuyen_den') return Icons.arrow_downward;

    return Icons.receipt;
  }

  Widget _buildThongBao() {
    if (_thongBao == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _laLoi ? Colors.red.shade50 : Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _laLoi ? Colors.red : Colors.green,
        ),
      ),
      child: Text(
        _thongBao!,
        style: TextStyle(
          color: _laLoi ? Colors.red : Colors.green,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.deepPurple,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurple.withOpacity(0.18),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _hoTen.isEmpty ? 'Ví điện tử của bạn' : _hoTen,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _email,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 22),
          const Text(
            'Số dư hiện tại',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 6),
          Text(
            _dinhDangTien(_soDu),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutChucNang() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _nutChucNang(
              icon: Icons.add,
              label: 'Nạp',
              value: 1,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _nutChucNang(
              icon: Icons.remove,
              label: 'Rút',
              value: 2,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _nutChucNang(
              icon: Icons.send,
              label: 'Chuyển',
              value: 3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _nutChucNang({
    required IconData icon,
    required String label,
    required int value,
  }) {
    final dangChon = _cheDo == value;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: _dangXuLy
          ? null
          : () {
        setState(() {
          _cheDo = dangChon ? 0 : value;
          _thongBao = null;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: dangChon ? Colors.deepPurple : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xffeee4ff)),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: dangChon ? Colors.white : Colors.deepPurple,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: dangChon ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormDangChon() {
    if (_cheDo == 0) return const SizedBox.shrink();

    if (_cheDo == 4) {
      return _buildProfile();
    }

    if (_cheDo == 3) {
      return _buildChuyenTien();
    }

    return _buildNapRut();
  }

  Widget _buildProfile() {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Quản lý profile',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _hoTenController,
              decoration: const InputDecoration(
                labelText: 'Họ tên',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _sdtController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Số điện thoại',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _dangXuLy ? null : _luuHoSo,
                icon: const Icon(Icons.save),
                label: const Text('Lưu profile'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNapRut() {
    final laNap = _cheDo == 1;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              laNap ? 'Nạp tiền' : 'Rút tiền',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _soTienController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Số tiền',
                hintText: 'Ví dụ: 50000',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.attach_money),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _dangXuLy ? null : (laNap ? _napTien : _rutTien),
                icon: Icon(laNap ? Icons.add : Icons.remove),
                label: Text(laNap ? 'Xác nhận nạp' : 'Xác nhận rút'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChuyenTien() {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Chuyển khoản',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailNhanController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email người nhận',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _soTienChuyenController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Số tiền chuyển',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.attach_money),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _dangXuLy ? null : _chuyenTien,
                icon: const Icon(Icons.send),
                label: const Text('Xác nhận chuyển'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThongKe() {
    final moc = DateTime.now().subtract(Duration(days: _khoangThongKe));

    double tienVao = 0;
    double tienRa = 0;

    for (final gd in _dsGiaoDich) {
      final createdAt = gd['createdAt'];

      if (createdAt is! Timestamp) continue;
      if (!createdAt.toDate().isAfter(moc)) continue;

      final loai = gd['loai']?.toString() ?? '';
      final soTien = gd['soTien'] is num ? gd['soTien'] as num : 0;

      if (loai == 'nap_tien' || loai == 'chuyen_den') {
        tienVao += soTien.toDouble();
      } else {
        tienRa += soTien.toDouble();
      }
    }

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Thống kê dòng tiền',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                ),
                DropdownButton<int>(
                  value: _khoangThongKe,
                  items: const [
                    DropdownMenuItem(value: 30, child: Text('1 tháng')),
                    DropdownMenuItem(value: 90, child: Text('1 quý')),
                    DropdownMenuItem(value: 365, child: Text('1 năm')),
                  ],
                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      _khoangThongKe = value;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _boxThongKe(
                    title: 'Tiền vào',
                    value: _dinhDangTien(tienVao),
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _boxThongKe(
                    title: 'Tiền ra',
                    value: _dinhDangTien(tienRa),
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _boxThongKe({
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildLichSu() {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Lịch sử giao dịch',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (_dsGiaoDich.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('Chưa có giao dịch nào'),
                ),
              )
            else
              ..._dsGiaoDich.map(_itemGiaoDich),
          ],
        ),
      ),
    );
  }

  Widget _itemGiaoDich(Map<String, dynamic> data) {
    final loai = data['loai']?.toString() ?? '';
    final moTa = data['moTa']?.toString() ?? '';
    final soTien = data['soTien'] is num ? data['soTien'] as num : 0;
    final createdAt = data['createdAt'];

    String ngay = 'Đang cập nhật';

    if (createdAt is Timestamp) {
      final d = createdAt.toDate();
      ngay =
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xffeee4ff)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: _mauLoai(loai).withOpacity(0.1),
            child: Icon(_iconLoai(loai), color: _mauLoai(loai)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tenLoai(loai),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(moTa),
                Text(
                  ngay,
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            _dinhDangTien(soTien),
            style: TextStyle(
              color: _mauLoai(loai),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _lamMoi() async {
    await _taiDuLieu();
    _datThongBao('Đã làm mới dữ liệu.', false);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Bài 6 - Ví điện tử')),
        body: const Center(
          child: Text('Bạn cần đăng nhập ở Bài 5.1 trước.'),
        ),
      );
    }

    if (_dangTai) {
      return const Scaffold(
        backgroundColor: Color(0xfff7f4ff),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xfff7f4ff),
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text('Bài 6 - Ví điện tử'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            onPressed: _dangXuLy
                ? null
                : () {
              setState(() {
                _cheDo = _cheDo == 4 ? 0 : 4;
                _thongBao = null;
              });
            },
            icon: const Icon(Icons.person),
          ),
          IconButton(
            tooltip: 'Làm mới',
            onPressed: _dangXuLy ? null : _lamMoi,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _taiDuLieu,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            if (_dangXuLy) const LinearProgressIndicator(),
            _buildThongBao(),
            _buildHeader(),
            _buildNutChucNang(),
            _buildFormDangChon(),
            _buildThongKe(),
            _buildLichSu(),
          ],
        ),
      ),
    );
  }
}