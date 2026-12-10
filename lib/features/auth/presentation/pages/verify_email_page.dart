import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/localization/app_language.dart';
import '../cubit/auth_cubit.dart';

class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({super.key});
  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  bool _sending = false;
  String? _message;

  Future<void> _resend() async {
    setState(() { _sending = true; _message = null; });
    try {
      await FirebaseAuth.instance.currentUser?.sendEmailVerification();
      if (mounted) setState(() => _message = textFor(context,
        'أرسلنا رسالة تحقق جديدة إلى بريدك الإلكتروني.',
        'A new verification email has been sent.'));
    } catch (_) {
      if (mounted) setState(() => _message = textFor(context,
        'تعذر إرسال الرسالة. حاولي مرة أخرى.',
        'Could not send the email. Please try again.'));
    } finally { if (mounted) setState(() => _sending = false); }
  }

  Future<void> _check() async {
    await FirebaseAuth.instance.currentUser?.reload();
    await context.read<AuthCubit>().loadCurrentUser();
    if (!mounted) return;
    final verified = context.read<AuthCubit>().state.user?.isEmailVerified ?? false;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(verified
      ? textFor(context, 'تم التحقق من بريدك بنجاح!', 'Email verified successfully!')
      : textFor(context, 'لم يتم التحقق بعد. افتحي الرسالة ثم حاولي مجدداً.', 'Not verified yet. Open the email and try again.'))));
  }

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final email = context.select((AuthCubit c) => c.state.user?.email ?? '');
    return Scaffold(body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24), child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440), child: Card(
          child: Padding(padding: const EdgeInsets.all(24), child: Column(
            mainAxisSize: MainAxisSize.min, children: [
              const CircleAvatar(radius: 38, child: Icon(Icons.mark_email_read_outlined, size: 38)),
              const SizedBox(height: 20),
              Text(ar ? 'تحققي من بريدك الإلكتروني' : 'Verify your email',
                textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text(ar ? 'أرسلنا رابط تحقق إلى:' : 'We sent a verification link to', textAlign: TextAlign.center),
              const SizedBox(height: 6),
              Directionality(textDirection: TextDirection.ltr, child: Text(email, style: const TextStyle(fontWeight: FontWeight.w700))),
              const SizedBox(height: 12),
              Text(ar ? 'ارسالة واضغط على الرابط لتفعيل حسابك.' : 'Open the message and tap the link to activate your account.', textAlign: TextAlign.center),
              const SizedBox(height: 20),
              SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: _check,
                icon: const Icon(Icons.verified_outlined), label: Text(ar ? 'تحققت من بريدي' : 'I verified my email'))),
              TextButton.icon(onPressed: _sending ? null : _resend,
                icon: _sending ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.refresh),
                label: Text(ar ? 'إعادة إرسال الرسالة' : 'Resend verification email')),
              if (_message != null) Text(_message!, textAlign: TextAlign.center),
              TextButton(onPressed: () => context.read<AuthCubit>().signOut(),
                child: Text(ar ? 'تسجيل الخروج' : 'Sign out')),
            ],
          )),
        ),
      ),
    ))));
  }
}
