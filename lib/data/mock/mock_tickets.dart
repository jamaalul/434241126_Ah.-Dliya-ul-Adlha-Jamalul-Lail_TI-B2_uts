import '../../domain/entities/ticket.dart';
import '../../domain/entities/comment.dart';
import '../../domain/enums/ticket_status.dart';
import '../../domain/enums/ticket_priority.dart';

final List<Ticket> mockTickets = [
  Ticket(
    id: 't1',
    title: 'Laptop tidak bisa menyala',
    description:
        'Laptop saya tiba-tiba mati dan tidak bisa dinyalakan kembali sejak pagi tadi. Sudah dicoba mengisi daya selama 1 jam namun tetap tidak bisa menyala.',
    category: 'Hardware',
    status: TicketStatus.inProgress,
    priority: TicketPriority.high,
    createdAt: DateTime.now().subtract(const Duration(days: 3)),
    updatedAt: DateTime.now().subtract(const Duration(hours: 5)),
    createdByUserId: 'u3',
    assignedToUserId: 'u2',
    comments: [
      Comment(
        id: 'c1',
        ticketId: 't1',
        authorId: 'u2',
        content:
            'Halo Budi, kami sudah menerima laporan Anda. Mohon coba tekan tombol power selama 30 detik untuk hard reset.',
        createdAt: DateTime.now().subtract(const Duration(days: 2, hours: 20)),
      ),
      Comment(
        id: 'c2',
        ticketId: 't1',
        authorId: 'u3',
        content:
            'Sudah dicoba tapi masih tidak bisa. Lampu charger juga tidak menyala.',
        createdAt: DateTime.now().subtract(const Duration(days: 2, hours: 18)),
      ),
      Comment(
        id: 'c3',
        ticketId: 't1',
        authorId: 'u2',
        content:
            'Baik, kami akan kirimkan teknisi untuk memeriksa langsung. Mohon tunggu konfirmasi jadwal.',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ],
  ),
  Ticket(
    id: 't2',
    title: 'Tidak bisa login ke sistem ERP',
    description:
        'Akun saya tidak bisa login ke sistem ERP perusahaan. Muncul error "Invalid credentials" padahal saya yakin password sudah benar.',
    category: 'Software',
    status: TicketStatus.open,
    priority: TicketPriority.high,
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
    updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
    createdByUserId: 'u3',
    assignedToUserId: null,
    comments: [
      Comment(
        id: 'c4',
        ticketId: 't2',
        authorId: 'u3',
        content: 'Sudah coba reset password tapi tetap gagal login.',
        createdAt: DateTime.now().subtract(const Duration(hours: 20)),
      ),
      Comment(
        id: 'c5',
        ticketId: 't2',
        authorId: 'u1',
        content:
            'Kami sedang investigasi masalah ini. Ada beberapa akun lain yang juga terkena dampak.',
        createdAt: DateTime.now().subtract(const Duration(hours: 10)),
      ),
    ],
  ),
  Ticket(
    id: 't3',
    title: 'Koneksi internet sangat lambat',
    description:
        'Koneksi internet di lantai 3 sangat lambat sejak kemarin. Upload dan download speed hanya 1-2 Mbps padahal seharusnya 100 Mbps.',
    category: 'Network',
    status: TicketStatus.resolved,
    priority: TicketPriority.medium,
    createdAt: DateTime.now().subtract(const Duration(days: 5)),
    updatedAt: DateTime.now().subtract(const Duration(days: 1)),
    createdByUserId: 'u3',
    assignedToUserId: 'u4',
    comments: [
      Comment(
        id: 'c6',
        ticketId: 't3',
        authorId: 'u4',
        content:
            'Kami sudah cek router di lantai 3. Ada kabel yang longgar, sudah diperbaiki.',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      Comment(
        id: 'c7',
        ticketId: 't3',
        authorId: 'u3',
        content: 'Koneksi sudah normal kembali. Terima kasih!',
        createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 12)),
      ),
    ],
  ),
  Ticket(
    id: 't4',
    title: 'Printer tidak bisa mencetak',
    description:
        'Printer di ruang rapat lantai 2 tidak bisa mencetak. Dokumen sudah terkirim ke printer tapi tidak ada output.',
    category: 'Hardware',
    status: TicketStatus.inProgress,
    priority: TicketPriority.medium,
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
    updatedAt: DateTime.now().subtract(const Duration(hours: 8)),
    createdByUserId: 'u3',
    assignedToUserId: 'u2',
    comments: [
      Comment(
        id: 'c8',
        ticketId: 't4',
        authorId: 'u2',
        content: 'Sudah cek driver printer? Coba uninstall dan install ulang.',
        createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 10)),
      ),
      Comment(
        id: 'c9',
        ticketId: 't4',
        authorId: 'u3',
        content:
            'Sudah dicoba tapi masih belum bisa. Queue print juga sudah dihapus.',
        createdAt: DateTime.now().subtract(const Duration(hours: 8)),
      ),
    ],
  ),
  Ticket(
    id: 't5',
    title: 'Email tidak bisa dikirim',
    description:
        'Tidak bisa mengirim email sejak pagi. Selalu muncul error "SMTP connection failed".',
    category: 'Software',
    status: TicketStatus.closed,
    priority: TicketPriority.high,
    createdAt: DateTime.now().subtract(const Duration(days: 7)),
    updatedAt: DateTime.now().subtract(const Duration(days: 4)),
    createdByUserId: 'u3',
    assignedToUserId: 'u2',
    comments: [
      Comment(
        id: 'c10',
        ticketId: 't5',
        authorId: 'u2',
        content:
            'Masalah SMTP server sudah diperbaiki oleh tim infrastruktur. Mohon coba kembali.',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      Comment(
        id: 'c11',
        ticketId: 't5',
        authorId: 'u3',
        content: 'Sudah bisa kembali. Terima kasih atas penanganannya.',
        createdAt: DateTime.now().subtract(const Duration(days: 4, hours: 6)),
      ),
    ],
  ),
  Ticket(
    id: 't6',
    title: 'Software antivirus memblokir aplikasi',
    description:
        'Antivirus di laptop saya memblokir aplikasi internal perusahaan dan menganggapnya sebagai virus. Tidak bisa membuka aplikasi tersebut.',
    category: 'Software',
    status: TicketStatus.open,
    priority: TicketPriority.medium,
    createdAt: DateTime.now().subtract(const Duration(hours: 6)),
    updatedAt: DateTime.now().subtract(const Duration(hours: 6)),
    createdByUserId: 'u3',
    assignedToUserId: null,
    comments: [
      Comment(
        id: 'c12',
        ticketId: 't6',
        authorId: 'u3',
        content:
            'Sudah coba whitelist tapi tetap diblokir setiap kali aplikasi dijalankan.',
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      ),
    ],
  ),
  Ticket(
    id: 't7',
    title: 'Monitor layar berkedip',
    description:
        'Monitor di meja kerja saya layarnya berkedip-kedip terus, sangat mengganggu pekerjaan dan membuat mata cepat lelah.',
    category: 'Hardware',
    status: TicketStatus.open,
    priority: TicketPriority.low,
    createdAt: DateTime.now().subtract(const Duration(hours: 12)),
    updatedAt: DateTime.now().subtract(const Duration(hours: 12)),
    createdByUserId: 'u3',
    assignedToUserId: null,
    comments: [
      Comment(
        id: 'c13',
        ticketId: 't7',
        authorId: 'u3',
        content:
            'Sudah coba ganti kabel VGA, masalah masih ada. Mungkin ada kerusakan pada panel monitor.',
        createdAt: DateTime.now().subtract(const Duration(hours: 10)),
      ),
      Comment(
        id: 'c14',
        ticketId: 't7',
        authorId: 'u1',
        content:
            'Kami akan jadwalkan pengecekan unit monitor Anda. Mohon tunggu konfirmasi.',
        createdAt: DateTime.now().subtract(const Duration(hours: 8)),
      ),
    ],
  ),
  Ticket(
    id: 't8',
    title: 'VPN tidak bisa terkoneksi dari rumah',
    description:
        'Saya tidak bisa terkoneksi ke VPN perusahaan saat bekerja dari rumah. Selalu timeout setelah mencoba koneksi.',
    category: 'Network',
    status: TicketStatus.inProgress,
    priority: TicketPriority.high,
    createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 8)),
    updatedAt: DateTime.now().subtract(const Duration(hours: 4)),
    createdByUserId: 'u3',
    assignedToUserId: 'u4',
    comments: [
      Comment(
        id: 'c15',
        ticketId: 't8',
        authorId: 'u4',
        content:
            'Apakah Anda sudah mencoba dengan client VPN versi terbaru? Mohon update ke versi 4.2.1.',
        createdAt: DateTime.now().subtract(const Duration(hours: 6)),
      ),
    ],
  ),
  Ticket(
    id: 't9',
    title: 'Data Excel tidak bisa dibuka',
    description:
        'File Excel penting tidak bisa dibuka, muncul pesan "File is corrupted". File ini berisi data laporan bulanan yang sangat dibutuhkan.',
    category: 'Software',
    status: TicketStatus.resolved,
    priority: TicketPriority.high,
    createdAt: DateTime.now().subtract(const Duration(days: 4)),
    updatedAt: DateTime.now().subtract(const Duration(days: 2)),
    createdByUserId: 'u3',
    assignedToUserId: 'u2',
    comments: [
      Comment(
        id: 'c16',
        ticketId: 't9',
        authorId: 'u2',
        content:
            'Coba buka via Open and Repair di Excel. Jika tidak berhasil, kirimkan file ke kami.',
        createdAt: DateTime.now().subtract(const Duration(days: 3, hours: 10)),
      ),
      Comment(
        id: 'c17',
        ticketId: 't9',
        authorId: 'u3',
        content: 'Berhasil dipulihkan dengan Open and Repair. Terima kasih!',
        createdAt: DateTime.now().subtract(const Duration(days: 2, hours: 6)),
      ),
    ],
  ),
  Ticket(
    id: 't10',
    title: 'Akses ke server file terbatas',
    description:
        'Saya tidak bisa mengakses folder di server file yang seharusnya bisa saya akses berdasarkan jabatan saya. Muncul "Access Denied".',
    category: 'Other',
    status: TicketStatus.closed,
    priority: TicketPriority.low,
    createdAt: DateTime.now().subtract(const Duration(days: 10)),
    updatedAt: DateTime.now().subtract(const Duration(days: 8)),
    createdByUserId: 'u3',
    assignedToUserId: 'u4',
    comments: [
      Comment(
        id: 'c18',
        ticketId: 't10',
        authorId: 'u4',
        content:
            'Hak akses sudah disesuaikan dengan jabatan Anda. Mohon coba kembali.',
        createdAt: DateTime.now().subtract(const Duration(days: 9)),
      ),
      Comment(
        id: 'c19',
        ticketId: 't10',
        authorId: 'u3',
        content: 'Sudah bisa diakses. Terima kasih.',
        createdAt: DateTime.now().subtract(const Duration(days: 8, hours: 6)),
      ),
    ],
  ),
];
