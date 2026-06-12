import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/contact.dart';
import '../screen/contact_form.dart'; // Import halaman form untuk mengedit

class ContactDetailPage extends StatefulWidget {
  final ContactModel contact;
  const ContactDetailPage({super.key, required this.contact});

  @override
  State<ContactDetailPage> createState() => _ContactDetailPageState();
}

class _ContactDetailPageState extends State<ContactDetailPage> {
  late ContactModel currentContact;

  @override
  void initState() {
    super.initState();
    currentContact = widget.contact; // Simpan ke state lokal agar UI bisa ter-refresh jika diubah
  }

  // Fungsi konfirmasi hapus data
  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Hapus Kontak'),
          content: Text('Apakah Anda yakin ingin menghapus kontak "${currentContact.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                if (currentContact.id != null) {
                  await DatabaseHelper.instance.deleteContact(currentContact.id!);
                  if (!mounted) return;
                  
                  Navigator.pop(context); // Tutup dialog
                  Navigator.pop(context, true); // Kembali ke list membawa sinyal refresh (true)
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Kontak berhasil dihapus')),
                  );
                }
              },
              child: const Text('Hapus', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isMale = currentContact.gender == 'L';
    final Color themeColor = isMale ? Colors.blue : Colors.pink;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Kontak'),
        elevation: 0,
        actions: [
          // Tombol Edit
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.orange),
            onPressed: () async {
              // Buka form dengan mengirim data saat ini
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ContactForm(contact: currentContact),
                ),
              );

              // Jika dari halaman form membawa status sukses (true)
              if (result == true) {
                // Ambil data terbaru dari database untuk memperbarui UI Detail
                final updatedData = await DatabaseHelper.instance.queryAllContacts();
                final matchingContact = updatedData.firstWhere((element) => element['id'] == currentContact.id);
                
                setState(() {
                  currentContact = ContactModel.fromMap(matchingContact);
                });
              }
            },
          ),
          // Tombol Hapus
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: _showDeleteDialog,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: themeColor,
                    child: Text(
                      currentContact.name.isNotEmpty ? currentContact.name.toUpperCase()[0] : '?',
                      style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    currentContact.name,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isMale ? 'Laki-laki' : 'Perempuan',
                    style: TextStyle(fontSize: 14, color: themeColor, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildDetailItem(icon: Icons.phone, title: 'Nomor Telepon', subtitle: currentContact.phone, iconColor: themeColor),
                      const Divider(height: 24),
                      _buildDetailItem(icon: Icons.email, title: 'Email', subtitle: currentContact.email, iconColor: themeColor),
                      const Divider(height: 24),
                      _buildDetailItem(icon: Icons.location_on, title: 'Alamat', subtitle: currentContact.address.isNotEmpty ? currentContact.address : '-', iconColor: themeColor),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem({required IconData icon, required String title, required String subtitle, required Color iconColor}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: iconColor.withAlpha(26), shape: BoxShape.circle),
          child: Icon(icon, color: iconColor, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w500)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87)),
            ],
          ),
        ),
      ],
    );
  }
}
