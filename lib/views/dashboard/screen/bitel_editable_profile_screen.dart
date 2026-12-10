import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../../base/api/services/user_profile_service.dart';
import '../../../base/utils/local_storage.dart';
import '../widget/bitel_contact_footer.dart';
import '../widget/home_skeleton.dart';

class BitelEditableProfileScreen extends StatefulWidget {
  const BitelEditableProfileScreen({super.key});

  @override
  State<BitelEditableProfileScreen> createState() =>
      _BitelEditableProfileScreenState();
}

class _BitelEditableProfileScreenState
    extends State<BitelEditableProfileScreen> {
  static const _yellow = Color(0xFFFCD402);
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _emailController = TextEditingController();
  final _whatsapp = TextEditingController();
  bool _editing = false;
  bool _loading = true;
  bool _saving = false;
  String _activeField = 'name';
  File? _avatar;
  User? _user;

  String get _email => _user?.email?.trim() ?? LocalStorage.email.trim();
  String get _initial {
    final value = _name.text.trim();
    return value.isEmpty ? 'B' : value[0].toUpperCase();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    Map<String, dynamic>? profile;
    try {
      profile = await UserProfileService.getProfile(user);
    } catch (_) {
      profile = null;
    }
    _user = user;
    _emailController.text = user.email?.trim() ?? LocalStorage.email.trim();
    _name.text = (profile?['fullName']?.toString().trim().isNotEmpty == true
            ? profile!['fullName'].toString()
            : user.displayName ?? LocalStorage.fullName)
        .trim();
    _whatsapp.text =
        (profile?['whatsappNumber']?.toString() ?? LocalStorage.phoneNumber)
            .trim();
    final savedAvatar = GetStorage().read<String>('profile_avatar_${user.uid}');
    if (savedAvatar != null && await File(savedAvatar).exists()) {
      _avatar = File(savedAvatar);
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _pickAvatar() async {
    final user = _user;
    if (user == null) return;
    try {
      final picked = await ImagePicker().pickImage(
          source: ImageSource.gallery, imageQuality: 78, maxWidth: 640);
      if (picked == null) return;
      final directory = await getApplicationDocumentsDirectory();
      final avatar = await File(picked.path)
          .copy('${directory.path}/profile_avatar_${user.uid}.jpg');
      await GetStorage().write('profile_avatar_${user.uid}', avatar.path);
      await FileImage(avatar).evict();
      if (mounted) setState(() => _avatar = avatar);
    } catch (_) {
      if (mounted) {
        Get.snackbar(
            'Photo unavailable', 'Please try selecting your photo again.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFF222222),
            colorText: Colors.white);
      }
    }
  }

  Future<void> _save() async {
    final user = _user;
    if (user == null || !_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    try {
      await UserProfileService.saveProfile(
        user: user,
        fullName: _name.text,
        whatsappNumber: _whatsapp.text,
      );
      if (!mounted) return;
      setState(() => _editing = false);
      Get.snackbar('Profile saved', 'Your profile has been updated.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF222222),
          colorText: Colors.white);
    } catch (_) {
      if (mounted) {
        Get.snackbar('Could not save', 'Please try again.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFF222222),
            colorText: Colors.white);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _emailController.dispose();
    _whatsapp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          elevation: 0,
          title: const Text('Profile',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
          centerTitle: true,
          actions: [
            if (!_loading && !_editing)
              TextButton.icon(
                onPressed: () => setState(() {
                  _editing = true;
                  _activeField = 'name';
                }),
                icon: const Icon(Icons.edit_outlined, color: _yellow, size: 19),
                label: const Text('Edit',
                    style: TextStyle(color: Colors.white, fontSize: 14)),
              ),
            const SizedBox(width: 12),
          ],
        ),
        body: _loading
            ? _profileSkeleton()
            : _user == null
                ? const Center(
                    child: Text('Sign in to view your profile.',
                        style: TextStyle(color: Colors.white70)))
                : Form(
                    key: _formKey,
                    child: Column(children: [
                      Expanded(
                          child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                        children: [
                          Center(
                              child: Stack(clipBehavior: Clip.none, children: [
                            CircleAvatar(
                              radius: 43,
                              backgroundColor: const Color(0xFF282828),
                              backgroundImage:
                                  _avatar == null ? null : FileImage(_avatar!),
                              child: Text(_initial,
                                  style: TextStyle(
                                      color: _avatar == null
                                          ? Colors.white
                                          : Colors.transparent,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w500)),
                            ),
                            if (_editing)
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: InkWell(
                                  onTap: _pickAvatar,
                                  customBorder: const CircleBorder(),
                                  child: Container(
                                    width: 30,
                                    height: 30,
                                    decoration: const BoxDecoration(
                                        color: _yellow, shape: BoxShape.circle),
                                    child: const Icon(Icons.camera_alt_outlined,
                                        color: Colors.black, size: 18),
                                  ),
                                ),
                              ),
                          ])),
                          const SizedBox(height: 10),
                          Text(
                              _name.text.trim().isEmpty
                                  ? 'Bitel user'
                                  : _name.text.trim(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          Text(_email,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 12.5)),
                          const SizedBox(height: 5),
                          Text(_whatsapp.text.trim(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 12.5)),
                          const SizedBox(height: 16),
                          _sectionTitle('Personal Information'),
                          const SizedBox(height: 17),
                          _field(
                              controller: _name,
                              label: 'Name',
                              icon: Icons.phone_outlined,
                              fieldKey: 'name',
                              validator: (value) =>
                                  value == null || value.trim().length < 2
                                      ? 'Enter your full name.'
                                      : null),
                          _field(
                              controller: _emailController,
                              label: 'Email',
                              icon: Icons.mail_outline,
                              fieldKey: 'email',
                              enabled: false),
                          _field(
                              controller: _whatsapp,
                              label: 'WhatsApp Number',
                              icon: Icons.phone_outlined,
                              fieldKey: 'phone',
                              keyboardType: TextInputType.phone,
                              validator: (value) => value == null ||
                                      value
                                              .replaceAll(RegExp(r'\D'), '')
                                              .length <
                                          10
                                  ? 'Enter a valid WhatsApp number.'
                                  : null),
                          const SizedBox(height: 26),
                          const BitelContactFooter(),
                        ],
                      )),
                      if (_editing)
                        SafeArea(
                          top: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                            child: SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: _saving ? null : _save,
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: _yellow,
                                    foregroundColor: Colors.black,
                                    shape: const StadiumBorder()),
                                child: Text(_saving ? 'Saving…' : 'Save',
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700)),
                              ),
                            ),
                          ),
                        ),
                    ]),
                  ),
      );

  Widget _profileSkeleton() => ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          const Center(child: HomeSkeleton(width: 86, height: 86, radius: 43)),
          const SizedBox(height: 11),
          const Center(child: HomeSkeleton(width: 130, height: 17, radius: 7)),
          const SizedBox(height: 9),
          const Center(child: HomeSkeleton(width: 185, height: 13, radius: 6)),
          const SizedBox(height: 8),
          const Center(child: HomeSkeleton(width: 112, height: 13, radius: 6)),
          const SizedBox(height: 18),
          Row(children: const [
            Expanded(
                child:
                    HomeSkeleton(width: double.infinity, height: 1, radius: 0)),
            SizedBox(width: 12),
            HomeSkeleton(width: 148, height: 17, radius: 7),
            SizedBox(width: 12),
            Expanded(
                child:
                    HomeSkeleton(width: double.infinity, height: 1, radius: 0)),
          ]),
          const SizedBox(height: 18),
          for (var i = 0; i < 3; i++) ...[
            _skeletonField(valueWidth: i == 1 ? 210 : 150),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 22),
          const Center(child: HomeSkeleton(width: 150, height: 16, radius: 7)),
          const SizedBox(height: 18),
          const Center(child: HomeSkeleton(width: 250, height: 12, radius: 6)),
          const SizedBox(height: 12),
          const Center(child: HomeSkeleton(width: 100, height: 12, radius: 6)),
        ],
      );

  Widget _skeletonField({required double valueWidth}) => Container(
        height: 64,
        color: const Color(0xFF1B1B1B),
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Row(children: [
          const HomeSkeleton(width: 24, height: 24, radius: 6),
          const SizedBox(width: 15),
          Expanded(
              child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HomeSkeleton(width: 72, height: 12, radius: 5),
              const SizedBox(height: 7),
              LayoutBuilder(
                  builder: (context, constraints) => HomeSkeleton(
                      width: valueWidth.clamp(0, constraints.maxWidth),
                      height: 16,
                      radius: 6)),
            ],
          )),
        ]),
      );

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String fieldKey,
    bool enabled = true,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: const Color(0xFF1B1B1B),
          border: Border(
              bottom: BorderSide(
                  color: _editing && _activeField == fieldKey && enabled
                      ? _yellow
                      : const Color(0xFF515151),
                  width: _editing && _activeField == fieldKey && enabled
                      ? 2.5
                      : 1)),
        ),
        child: Row(children: [
          SizedBox(
              width: 54,
              child: Icon(icon,
                  color: _editing && _activeField == fieldKey && enabled
                      ? Colors.white
                      : const Color(0xFF878787),
                  size: 24)),
          Expanded(
              child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      color: _editing && _activeField == fieldKey && enabled
                          ? _yellow
                          : const Color(0xFF969696),
                      fontSize: 13)),
              const SizedBox(height: 3),
              TextFormField(
                controller: controller,
                readOnly: !_editing || !enabled,
                keyboardType: keyboardType,
                validator: validator,
                onTap: () {
                  if (_editing && enabled)
                    setState(() => _activeField = fieldKey);
                },
                onChanged: (_) => setState(() {}),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600),
                decoration: const InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero),
              ),
            ],
          )),
          const SizedBox(width: 12),
        ]),
      ),
    );
  }

  Widget _sectionTitle(String title) => Row(children: [
        const Expanded(child: Divider(color: Color(0xFF353535), endIndent: 8)),
        Text(title,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500)),
        const Expanded(child: Divider(color: Color(0xFF353535), indent: 8)),
      ]);
}
