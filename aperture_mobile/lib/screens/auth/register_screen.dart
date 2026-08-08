import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../widgets/aperture_wordmark.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();

  int? _month;
  int? _day;
  int? _year;

  List<int> get _years {
    final now = DateTime.now().year;
    return List<int>.generate(90, (i) => now - i);
  }

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_month == null || _day == null || _year == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a valid birthdate')),
      );
      return;
    }

    final birthdate = '${_year!.toString().padLeft(4, '0')}-'
        '${_month!.toString().padLeft(2, '0')}-'
        '${_day!.toString().padLeft(2, '0')}';

    final auth = context.read<AuthProvider>();
    await auth.register(
      login: _loginController.text.trim(),
      password: _passwordController.text,
      name: _nameController.text.trim(),
      username: _usernameController.text.trim(),
      birthdate: birthdate,
    );

    if (!mounted) {
      return;
    }

    if (auth.error == null) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ApertureWordmark(size: 34),
                const SizedBox(height: 22),
                TextFormField(
                  controller: _loginController,
                  decoration: const InputDecoration(labelText: 'Mobile number or email'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password'),
                  validator: (value) {
                    if (value == null || value.length < 6) {
                      return 'Minimum 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _monthField()),
                    const SizedBox(width: 10),
                    Expanded(child: _dayField()),
                    const SizedBox(width: 10),
                    Expanded(child: _yearField()),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(labelText: 'Username'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Required';
                    }
                    return null;
                  },
                ),
                if (auth.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      auth.error!,
                      style: const TextStyle(color: Color(0xFFF85149), fontSize: 13),
                    ),
                  ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: auth.isBusy ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    backgroundColor: const Color(0xFF4A77CC),
                  ),
                  child: Text(auth.isBusy ? 'Registering...' : 'Log in'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _monthField() {
    return DropdownButtonFormField<int>(
      initialValue: _month,
      hint: const Text('Month'),
      items: List<DropdownMenuItem<int>>.generate(
        12,
        (i) => DropdownMenuItem<int>(value: i + 1, child: Text('${i + 1}')),
      ),
      onChanged: (value) => setState(() => _month = value),
    );
  }

  Widget _dayField() {
    return DropdownButtonFormField<int>(
      initialValue: _day,
      hint: const Text('Day'),
      items: List<DropdownMenuItem<int>>.generate(
        31,
        (i) => DropdownMenuItem<int>(value: i + 1, child: Text('${i + 1}')),
      ),
      onChanged: (value) => setState(() => _day = value),
    );
  }

  Widget _yearField() {
    return DropdownButtonFormField<int>(
      initialValue: _year,
      hint: const Text('Year'),
      items: _years
          .map((year) => DropdownMenuItem<int>(value: year, child: Text('$year')))
          .toList(),
      onChanged: (value) => setState(() => _year = value),
    );
  }
}
