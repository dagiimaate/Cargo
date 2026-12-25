import 'package:flutter/material.dart';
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

  void submit() {
    final auth = context.read<AuthProvider>();

    if (widget.register) {
      if (password.text != confirm.text) {
        message('Нууц үг таарахгүй байна');
        return;
      }

      final success = auth.register(
        name.text.trim(),
        phone.text.trim(),
        password.text,
      );

      if (success) {
        message('Амжилттай бүртгүүллээ');
        context.go('/login');
      } else {
        message('Мэдээлэл буруу эсвэл утас бүртгэлтэй байна');
      }
    } else {
      if (!auth.login(phone.text.trim(), password.text)) {
        message('Утас эсвэл нууц үг буруу');
      }
    }
  }

  Widget field(
    String label,
    String hint,
    IconData icon,
    TextEditingController controller, {
    bool secret = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        const SizedBox(height: 7),
        TextField(
          controller: controller,
          obscureText: secret && hidden,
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
                      hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () {
                      setState(() => hidden = !hidden);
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
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final register = widget.register;

    return Scaffold(
      backgroundColor: const Color(0xffEAF2FF),
      appBar: register
          ? AppBar(
              backgroundColor: Colors.transparent,
              centerTitle: true,
              title: const Text('Бүртгүүлэх'),
              leading: IconButton(
                onPressed: () => context.go('/login'),
                icon: const Icon(Icons.arrow_back_ios_new),
              ),
            )
          : null,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (!register) ...[
              const SizedBox(height: 30),
              const Icon(
                Icons.inventory_2_rounded,
                size: 85,
                color: Color(0xff1976D2),
              ),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  '«КАРГО»',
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

            const SizedBox(height: 6),

            Text(
              register
                  ? 'Системд хэрэглэгчээр бүртгүүлэх'
                  : 'Ачаагаа бүртгэж, явцыг хянах',
              style: const TextStyle(color: Colors.blueGrey),
            ),

            const SizedBox(height: 25),

            if (register)
              field(
                'Нэр',
                'Өөрийн нэрээ оруулна уу',
                Icons.person_outline,
                name,
              ),

            field(
              'Утасны дугаар',
              '8 оронтой утас (6-9-өөр эхэлнэ)',
              Icons.phone_outlined,
              phone,
            ),

            field(
              'Нууц үг',
              'Хамгийн багадаа 6 тэмдэгт',
              Icons.lock_outline,
              password,
              secret: true,
            ),

            if (register)
              field(
                'Нууц үг давтах',
                'Нууц үгээ дахин оруулна уу',
                Icons.lock_outline,
                confirm,
                secret: true,
              ),

            if (register)
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.white70,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.verified_user_outlined, color: Colors.blue),
                    SizedBox(width: 10),
                    Text('Роль: Хэрэглэгч'),
                  ],
                ),
              ),

            FilledButton(
              onPressed: submit,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xff101927),
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                register ? 'Бүртгүүлэх' : 'Нэвтрэх',
                style: const TextStyle(fontSize: 16),
              ),
            ),

            const SizedBox(height: 8),

            TextButton(
              onPressed: () {
                context.go(register ? '/login' : '/register');
              },
              child: Text(
                register ? 'Нэвтрэх хэсэг рүү буцах' : 'Шинээр бүртгүүлэх',
              ),
            ),

            if (!register) ...[
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xffDFE9F6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Туршилтын админ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 5),
                    Text('README-д заасан утас, нууц үгээр орно'),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
