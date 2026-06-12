import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('contact.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath =
        await getDatabasesPath(); // Mengambil direktori penyimpanan sistem
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  // Membuat struktur tabel kontak saat database pertama kali diinisialisasi
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE contacts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT NOT NULL,
        address TEXT NOT NULL,
        gender TEXT NOT NULL
      )
    ''');
  }

  // Fungsi untuk memasukkan data (Insert) formulir baru ke database
  Future<int> insertContact(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('contacts', row);
  }

  // Fungsi opsional jika halaman /contact-list ingin langsung membaca data SQLite

  Future<List<Map<String, dynamic>>> queryAllContacts() async {
    final db = await instance.database;
    return await db.query('contacts', orderBy: 'id DESC');
  }

  // Fungsi untuk memperbarui data kontak yang sudah ada
  Future<int> updateContact(Map<String, dynamic> row) async {
    final db = await instance.database;
    final id = row['id'];
    return await db.update('contacts', row, where: 'id = ?', whereArgs: [id]);
  }

  // Fungsi untuk menghapus kontak berdasarkan ID
  Future<int> deleteContact(int id) async {
    final db = await instance.database;
    return await db.delete('contacts', where: 'id = ?', whereArgs: [id]);
  }
}
