import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

class AuthScreen extends StatefulWidget {
  final bool register;

  const AuthScreen({super.key, this.register = false});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();

  bool hidden = true;
  bool confirmHidden = true;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> submit() async {
    final auth = context.read<AuthProvider>();

    if (auth.loading) return;

    FocusScope.of(context).unfocus();

    if (widget.register) {
      if (password.text != confirm.text) {
        message('Нууц үг таарахгүй байна');
        return;
      }

      final success = await auth.register(
        name.text.trim(),
        phone.text.trim(),
        password.text,
      );

      if (!mounted) return;

      if (success) {
        message('Бүртгэл амжилттай');
        context.go('/login');
      } else {
        message(auth.error ?? 'Бүртгэл амжилтгүй');
      }
    } else {
      final success = await auth.login(phone.text.trim(), password.text);

      if (!mounted) return;

      if (!success) {
        message(auth.error ?? 'Нэвтрэхэд алдаа гарлаа');
      }
    }
  }

  Widget field(
    String hint,
    IconData icon,
    TextEditingController controller, {
    bool secret = false,
    bool isConfirm = false,
  }) {
    final obscure = isConfirm ? confirmHidden : hidden;

    return Column(
      children: [
        TextField(
          controller: controller,
          obscureText: secret && obscure,
          keyboardType: controller == phone
              ? TextInputType.phone
              : TextInputType.text,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.blueGrey, fontSize: 13),
            prefixIcon: Icon(icon, size: 20),
            suffixIcon: secret
                ? IconButton(
                    icon: Icon(
                      obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () {
                      setState(() {
                        if (isConfirm) {
                          confirmHidden = !confirmHidden;
                        } else {
                          hidden = !hidden;
                        }
                      });
                    },
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xffD7DFEA)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xff193B68),
                width: 1.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final register = widget.register;
    final loading = context.watch<AuthProvider>().loading;

    return Scaffold(
      backgroundColor: const Color(0xffEAF2FF),
      appBar: register
          ? AppBar(
              backgroundColor: Colors.transparent,
              centerTitle: true,
              title: const Text('Бүртгүүлэх'),
              leading: IconButton(
                onPressed: loading ? null : () => context.go('/login'),
                icon: const Icon(Icons.arrow_back_ios_new),
              ),
            )
          : null,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            if (!register) ...[
              const SizedBox(height: 30),
              const Center(
                child: Text(
                  'КАРГО',
                  style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
                ),
              ),
              const Center(
                child: Text(
                  'Ачаа тээврийн систем',
                  style: TextStyle(color: Colors.blueGrey),
                ),
              ),
              const SizedBox(height: 38),
            ],

            Text(
              register ? 'Шинээр бүртгүүлэх' : 'Нэвтрэх',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 30),

            if (register)
              field(
                'Хэрэглэгчийн нэрээ оруулна уу',
                Icons.person_outline,
                name,
              ),

            field('Утасны дугаараа оруулна уу', Icons.phone_outlined, phone),

            field(
              'Нууц үгээ оруулна уу',
              Icons.lock_outline,
              password,
              secret: true,
            ),

            if (register)
              field(
                'Нууц үгээ дахин оруулна уу',
                Icons.lock_outline,
                confirm,
                secret: true,
                isConfirm: true,
              ),

            FilledButton(
              onPressed: loading ? null : submit,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xff101927),
                disabledBackgroundColor: const Color(0xff53647A),
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      register ? 'Бүртгүүлэх' : 'Нэвтрэх',
                      style: const TextStyle(fontSize: 16),
                    ),
            ),

            const SizedBox(height: 8),

            TextButton(
              onPressed: loading
                  ? null
                  : () {
                      context.go(register ? '/login' : '/register');
                    },
              child: Text(
                register ? 'Нэвтрэх хэсэг рүү буцах' : 'Шинээр бүртгүүлэх',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
