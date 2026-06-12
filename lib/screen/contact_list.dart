import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/contact.dart';
import 'contact_form.dart'; // Import halaman form untuk mengedit
import 'contact_detail.dart';

class ContactList extends StatefulWidget {
  const ContactList({super.key});

  @override
  State<ContactList> createState() => _ContactListState();
}

class _ContactListState extends State<ContactList> {
  List<ContactModel> _allContacts = [];
  List<ContactModel> _filteredContacts = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _refreshContacts(); // Memuat data saat aplikasi pertama dibuka
  }

  // 2. Fungsi Mengambil Data dari SQLite
  Future<void> _refreshContacts() async {
    setState(() => _isLoading = true);

    final data = await DatabaseHelper.instance.queryAllContacts();

    setState(() {
      _allContacts = data.map((item) => ContactModel.fromMap(item)).toList();
      _filteredContacts = _allContacts; // Sinkronisasi awal data pencarian
      _isLoading = false;
    });
  }

  // 3. Logika Filter Pencarian (Nama & Telepon)
  void _filterContacts(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredContacts = _allContacts;
      } else {
        _filteredContacts = _allContacts
            .where(
              (contact) =>
                  contact.name.toLowerCase().contains(query.toLowerCase()) ||
                  contact.phone.contains(query),
            )
            .toList();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Kontak')),
      body: Column(
        children: [
          // Input Search Bar
          Container(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _filterContacts,
              decoration: const InputDecoration(
                labelText: 'Cari Nama atau Nomor...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          // Sub-Header Menu
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Kontak: ${_filteredContacts.length}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add, color: Colors.blue, size: 28),
                  onPressed: () async {
                    // Menunggu hasil dari halaman form
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ContactForm(), // Buka halaman form tanpa data (mode tambah)
                      ),
                    );

                    // Jika kembali membawa status sukses (true), refresh database
                    if (result == true) {
                      _refreshContacts();
                    }
                  },
                ),
              ],
            ),
          ),
          // Tampilan List Data
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredContacts.isEmpty
                ? const Center(child: Text('Tidak ada kontak ditemukan.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: _filteredContacts.length,
                    itemBuilder: (context, index) {
                      final contact = _filteredContacts[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6.0),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: contact.gender == 'L'
                                ? Colors.blue.shade100
                                : Colors.pink.shade100,
                            child: Text(
                              contact.name.isNotEmpty
                                  ? contact.name[0].toUpperCase()
                                  : '?',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: contact.gender == 'L'
                                    ? Colors.blue
                                    : Colors.pink,
                              ),
                            ),
                          ),
                          title: Text(
                            contact.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(contact.phone),
                              Text(
                                contact.address,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () async {
                            // Menunggu sinyal balik (result) dari halaman detail
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ContactDetailPage(contact: contact),
                              ),
                            );
                            
                            // Jika bernilai true (artinya ada data dihapus/diubah), segarkan daftar list
                            if (result == true) {
                              _refreshContacts();
                            }
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
