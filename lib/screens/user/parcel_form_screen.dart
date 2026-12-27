import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/parcel.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_parcels_provider.dart';
import '../../utils/parcel_rules.dart';
import '../../utils/validators.dart';

/// Ачаа нэмэх ба засах дэлгэц. parcelId байвал засна, байхгүй бол нэмнэ.
class ParcelFormScreen extends StatefulWidget {
  const ParcelFormScreen({super.key, this.parcelId});

  final int? parcelId;

  @override
  State<ParcelFormScreen> createState() => _ParcelFormScreenState();
}

class _ParcelFormScreenState extends State<ParcelFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _trackCodeController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isSaving = false;
  Parcel? _parcel; // засаж буй ачаа

  bool get _isEdit => widget.parcelId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _parcel = context.read<UserParcelsProvider>().findById(widget.parcelId!);
      _trackCodeController.text = _parcel?.trackCode ?? '';
      _descriptionController.text = _parcel?.description ?? '';
    }
  }

  @override
  void dispose() {
    _trackCodeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final user = context.read<AuthProvider>().currentUser!;
    final provider = context.read<UserParcelsProvider>();
    setState(() => _isSaving = true);

    String? error;
    if (_isEdit) {
      error = await provider.updateParcel(
        widget.parcelId!,
        user.id!,
        _trackCodeController.text,
        _descriptionController.text,
      );
    } else {
      error = await provider.addParcel(
        user.id!,
        _trackCodeController.text,
        _descriptionController.text,
      );
    }

    if (!mounted) return;
    setState(() => _isSaving = false);
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_isEdit ? 'Ачаа засагдлаа' : 'Ачаа нэмэгдлээ')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthProvider>().currentUser;

    // Засах үед: ачаа олдоогүй эсвэл засах эрхгүй бол форм харуулахгүй.
    if (_isEdit &&
        (_parcel == null || user == null || !canUserModify(user, _parcel!))) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ачаа засах')),
        body: const Center(
          child: Text('Зөвхөн «Бүртгүүлсэн» төлөвтэй өөрийн ачааг засна'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ачаа засах' : 'Ачаа нэмэх')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _trackCodeController,
                decoration: const InputDecoration(
                  labelText: 'Трак код',
                  helperText: '8-20 тэмдэгт, латин үсэг, тоо',
                  prefixIcon: Icon(Icons.qr_code),
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.characters,
                validator: validateTrackCode,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Барааны тайлбар',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: validateDescription,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Хадгалах'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
