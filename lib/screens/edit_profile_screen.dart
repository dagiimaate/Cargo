import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

class EditProfileScreen extends StatefulWidget {
  final bool changePassword;

  const EditProfileScreen({super.key, this.changePassword = false});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final name = TextEditingController();
  final oldPassword = TextEditingController();
  final newPassword = TextEditingController();
  final confirmPassword = TextEditingController();

  bool loading = false;
  bool hidden = true;

  @override
  void initState() {
    super.initState();

    name.text = context.read<AuthProvider>().name ?? '';
  }

  @override
  void dispose() {
    name.dispose();
    oldPassword.dispose();
    newPassword.dispose();
    confirmPassword.dispose();
    super.dispose();
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> save() async {
    if (loading) return;

    final auth = context.read<AuthProvider>();

    FocusScope.of(context).unfocus();

    if (widget.changePassword && newPassword.text != confirmPassword.text) {
      message('Шинэ нууц үг таарахгүй байна');
      return;
    }

    setState(() => loading = true);

    String? error;

    if (widget.changePassword) {
      error = await auth.changePassword(oldPassword.text, newPassword.text);
    } else {
      error = await auth.updateName(name.text);
    }

    if (!mounted) return;

    setState(() => loading = false);

    if (error != null) {
      message(error);
      return;
    }

    message(
      widget.changePassword
          ? 'Нууц үг амжилттай солигдлоо'
          : 'Мэдээлэл амжилттай шинэчлэгдлээ',
    );

    Navigator.pop(context);
  }

  Widget field(
    String hint,
    IconData icon,
    TextEditingController controller, {
    bool secret = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextField(
        controller: controller,
        obscureText: secret && hidden,
        enabled: !loading,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 14, color: Colors.blueGrey),
          prefixIcon: Icon(icon, size: 21),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xff193B68)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final changePassword = widget.changePassword;

    return Scaffold(
      backgroundColor: const Color(0xffEAF2FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: Text(
          changePassword ? 'Нууц үг солих' : 'Хувийн мэдээлэл засах',
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            const SizedBox(height: 30),

            Center(
              child: CircleAvatar(
                radius: 42,
                backgroundColor: const Color(0xffD6E5FB),
                child: Icon(
                  changePassword
                      ? Icons.lock_outline_rounded
                      : Icons.person_outline_rounded,
                  size: 43,
                  color: const Color(0xff193B68),
                ),
              ),
            ),

            const SizedBox(height: 35),

            if (changePassword) ...[
              field(
                'Одоогийн нууц үг',
                Icons.lock_outline,
                oldPassword,
                secret: true,
              ),

              field(
                'Шинэ нууц үг',
                Icons.lock_outline,
                newPassword,
                secret: true,
              ),

              field(
                'Шинэ нууц үг давтах',
                Icons.lock_outline,
                confirmPassword,
                secret: true,
              ),

              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: !hidden,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text(
                  'Нууц үг харуулах',
                  style: TextStyle(fontSize: 14),
                ),
                onChanged: (value) {
                  setState(() => hidden = !(value ?? false));
                },
              ),
            ] else ...[
              field('Хэрэглэгчийн нэр', Icons.person_outline, name),

              ListTile(
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: const Icon(Icons.phone_outlined),
                title: Text(context.read<AuthProvider>().phone ?? ''),
                trailing: const Icon(Icons.lock_outline, size: 18),
              ),
            ],

            const SizedBox(height: 25),

            FilledButton(
              onPressed: loading ? null : save,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xff172B4D),
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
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
                  : const Text('Хадгалах', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
