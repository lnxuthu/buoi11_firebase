import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'bai3.dart';
import 'bai6.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const Bai51App());
}

class Bai51App extends StatelessWidget {
  const Bai51App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bài 5.1 Firebase Auth',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.pink,
        useMaterial3: true,
      ),
      home: const KiemTraDangNhap(),
    );
  }
}

class KiemTraDangNhap extends StatelessWidget {
  const KiemTraDangNhap({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return const TrangChu();
        }

        return const TrangDangNhap();
      },
    );
  }
}

class TrangDangNhap extends StatefulWidget {
  const TrangDangNhap({super.key});

  @override
  State<TrangDangNhap> createState() => _TrangDangNhapState();
}

class _TrangDangNhapState extends State<TrangDangNhap> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _matKhauController = TextEditingController();

  bool _dangXuLy = false;

  @override
  void dispose() {
    _emailController.dispose();
    _matKhauController.dispose();
    super.dispose();
  }

  void _hienThongBao(String noiDung) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(noiDung)),
    );
  }

  Future<void> _dangNhapEmailMatKhau() async {
    final email = _emailController.text.trim();
    final matKhau = _matKhauController.text.trim();

    if (email.isEmpty || matKhau.isEmpty) {
      _hienThongBao('Vui lòng nhập email và mật khẩu');
      return;
    }

    setState(() {
      _dangXuLy = true;
    });

    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: matKhau,
      );

      _hienThongBao('Đăng nhập thành công');
    } on FirebaseAuthException catch (e) {
      _hienThongBao('Lỗi đăng nhập: ${e.message}');
    } catch (e) {
      _hienThongBao('Lỗi: $e');
    } finally {
      if (mounted) {
        setState(() {
          _dangXuLy = false;
        });
      }
    }
  }

  Future<void> _dangKyEmailMatKhau() async {
    final email = _emailController.text.trim();
    final matKhau = _matKhauController.text.trim();

    if (email.isEmpty || matKhau.isEmpty) {
      _hienThongBao('Vui lòng nhập email và mật khẩu');
      return;
    }

    if (matKhau.length < 6) {
      _hienThongBao('Mật khẩu phải từ 6 ký tự trở lên');
      return;
    }

    setState(() {
      _dangXuLy = true;
    });

    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: matKhau,
      );

      _hienThongBao('Đăng ký thành công');
    } on FirebaseAuthException catch (e) {
      _hienThongBao('Lỗi đăng ký: ${e.message}');
    } catch (e) {
      _hienThongBao('Lỗi: $e');
    } finally {
      if (mounted) {
        setState(() {
          _dangXuLy = false;
        });
      }
    }
  }

  Future<void> _quenMatKhau() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      _hienThongBao('Vui lòng nhập email để lấy lại mật khẩu');
      return;
    }

    try {
      await _auth.sendPasswordResetEmail(email: email);
      _hienThongBao('Đã gửi email đặt lại mật khẩu');
    } on FirebaseAuthException catch (e) {
      _hienThongBao('Lỗi: ${e.message}');
    } catch (e) {
      _hienThongBao('Lỗi: $e');
    }
  }

  Future<void> _dangNhapGoogle() async {
    setState(() {
      _dangXuLy = true;
    });

    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        _hienThongBao('Bạn đã hủy đăng nhập Google');
        return;
      }

      final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await _auth.signInWithCredential(credential);

      _hienThongBao('Đăng nhập Google thành công');
    } on FirebaseAuthException catch (e) {
      _hienThongBao('Lỗi Google Sign-In: ${e.message}');
    } catch (e) {
      _hienThongBao('Lỗi Google Sign-In: $e');
    } finally {
      if (mounted) {
        setState(() {
          _dangXuLy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff8f8f8),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 420),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.account_balance_wallet,
                    size: 72,
                    color: Colors.pink,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Appwrite App',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.pink,
                    ),
                  ),
                  const SizedBox(height: 32),

                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 14),

                  TextField(
                    controller: _matKhauController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                  ),
                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed:
                      _dangXuLy ? null : _dangNhapEmailMatKhau,
                      icon: const Icon(Icons.login),
                      label: const Text('Sign in'),
                    ),
                  ),

                  TextButton(
                    onPressed: _dangXuLy ? null : _dangKyEmailMatKhau,
                    child: const Text('Create Account'),
                  ),

                  TextButton(
                    onPressed: _dangXuLy ? null : _quenMatKhau,
                    child: const Text('Quên mật khẩu?'),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Hoặc đăng nhập bằng',
                    style: TextStyle(color: Colors.grey),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: _dangXuLy ? null : _dangNhapGoogle,
                      icon: const Icon(Icons.g_mobiledata, size: 32),
                      label: const Text('Google'),
                    ),
                  ),

                  if (_dangXuLy) ...[
                    const SizedBox(height: 20),
                    const CircularProgressIndicator(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TrangChu extends StatefulWidget {
  const TrangChu({super.key});

  @override
  State<TrangChu> createState() => _TrangChuState();
}

class _TrangChuState extends State<TrangChu> {
  int _tabDangChon = 0;

  Future<void> _dangXuat() async {
    await GoogleSignIn().signOut();
    await FirebaseAuth.instance.signOut();
  }

  Widget _layManHinhTheoTab(User? user) {
    switch (_tabDangChon) {
      case 0:
        return _TrangTaiKhoan(user: user, dangXuat: _dangXuat);
      case 1:
        return const Bai53SanPham();
      case 2:
        return const Bai6ViDienTu();
      default:
        return _TrangTaiKhoan(user: user, dangXuat: _dangXuat);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        children: [
          Expanded(
            child: _layManHinhTheoTab(user),
          ),
          BottomNavigationBar(
            currentIndex: _tabDangChon,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: Colors.deepPurple,
            onTap: (index) {
              if (_tabDangChon == index) return;

              setState(() {
                _tabDangChon = index;
              });
            },
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'Bài 5.1',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.shopping_bag),
                label: 'Bài 5.3',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.account_balance_wallet),
                label: 'Bài 6',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TrangTaiKhoan extends StatelessWidget {
  const _TrangTaiKhoan({
    required this.user,
    required this.dangXuat,
  });

  final User? user;
  final Future<void> Function() dangXuat;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bài 5.1 - Tài khoản'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: dangXuat,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.verified_user,
                  size: 72,
                  color: Colors.green,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Đăng nhập thành công',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text('Email: ${user?.email ?? 'Không có email'}'),
                const SizedBox(height: 8),
                Text('UID: ${user?.uid ?? ''}'),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: dangXuat,
                  icon: const Icon(Icons.logout),
                  label: const Text('Đăng xuất'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
