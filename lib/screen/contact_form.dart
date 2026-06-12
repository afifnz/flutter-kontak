import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/contact.dart'; // Sesuaikan path model ContactModel Anda

class ContactForm extends StatelessWidget {
  // Tambahkan parameter opsional contact untuk mode edit
  final ContactModel? contact; 
  const ContactForm({super.key, this.contact});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(contact == null ? 'Tambah Kontak' : 'Ubah Kontak'),
        toolbarHeight: 50.0,
      ),
      body: InputContact(contact: contact),
    );
  }
}

class InputContact extends StatefulWidget {
  final ContactModel? contact;
  const InputContact({super.key, this.contact});

  @override
  State<InputContact> createState() => _InputContactState();
}

class _InputContactState extends State<InputContact> {
  String? dropdownValue = 'L';
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Jika dalam mode edit, isi controller dengan data yang mau diubah
    if (widget.contact != null) {
      _nameController.text = widget.contact!.name;
      _phoneController.text = widget.contact!.phone;
      _emailController.text = widget.contact!.email;
      _addressController.text = widget.contact!.address;
      dropdownValue = widget.contact!.gender;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditMode = widget.contact != null;

    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          children: [
            // Field Nama
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nama', border: OutlineInputBorder()),
                validator: (value) => value == null || value.isEmpty ? 'Nama tidak boleh kosong' : null,
              ),
            ),
            // Field Telepon
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Nomor Telepon', border: OutlineInputBorder()),
                keyboardType: TextInputType.phone,
                validator: (value) => value == null || value.isEmpty ? 'Nomor telepon tidak boleh kosong' : null,
              ),
            ),
            // Field Email
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                keyboardType: TextInputType.emailAddress,
                validator: (value) => value == null || value.isEmpty ? 'Email tidak boleh kosong' : null,
              ),
            ),
            // Field Alamat
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'Alamat', border: OutlineInputBorder()),
                keyboardType: TextInputType.streetAddress,
              ),
            ),
            // Dropdown Gender
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: DropdownButtonFormField<String>(
                value: dropdownValue, // Menggunakan value, bukan initialValue agar reaktif saat edit
                decoration: const InputDecoration(labelText: 'Jenis Kelamin', border: OutlineInputBorder()),
                items: <String>['L', 'P'].map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(value: value, child: Text(value));
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() => dropdownValue = newValue);
                },
              ),
            ),
            // Tombol Simpan / Ubah
            Container(
              height: 50.0,
              margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 40),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
                  backgroundColor: isEditMode ? Colors.orange : Colors.blue,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    Map<String, dynamic> row = {
                      'name': _nameController.text,
                      'phone': _phoneController.text,
                      'email': _emailController.text,
                      'address': _addressController.text,
                      'gender': dropdownValue,
                    };

                    if (isEditMode) {
                      // Jalankan logika UPDATE jika dalam mode edit
                      row['id'] = widget.contact!.id;
                      await DatabaseHelper.instance.updateContact(row);
                    } else {
                      // Jalankan logika INSERT jika data baru
                      await DatabaseHelper.instance.insertContact(row);
                    }

                    if (!mounted) return;
                    
                    // Kembali dan beri tahu halaman sebelumnya bahwa terjadi perubahan data
                    Navigator.pop(context, true);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(isEditMode ? 'Data berhasil diperbarui' : 'Data berhasil disimpan'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                },
                child: Text(isEditMode ? 'Perbarui' : 'Simpan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
