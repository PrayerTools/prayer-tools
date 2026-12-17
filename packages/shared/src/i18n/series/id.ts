import type { SeriesLanguage } from '../email-series'
import { LIST_OF_100_URL, PRAYER_CYCLE_URL } from './links'

const id: SeriesLanguage = {
  common: {
    greeting: 'Halo {name},',
    greeting_none: 'Halo,',
    champion_reason: 'Anda menerima email ini karena Anda memulai kampanye doa di Prayer.Tools.',
    sign_off: '— {sender}'
  },
  emails: {
    // ── Ramadan intercessor ──
    'ramadan-i.why': {
      subject: 'Mengapa kita berdoa selama Ramadan',
      preheader: 'Bulan ketika banyak orang Muslim mencari Tuhan lebih sungguh daripada waktu lain mana pun.',
      body: `![Seorang pria menyembah dengan tangan terangkat](image:worship-hands.jpg)

Terima kasih telah mendaftar untuk berdoa bersama {site} selama Ramadan ini. Kami akan mengirimkan beberapa email singkat untuk menolong Anda bersiap berdoa.

## Mengapa berdoa bagi umat Muslim selama Ramadan?

Puasa Ramadan adalah salah satu dari lima rukun Islam. Selama sekitar 30 hari, umat Muslim berpuasa dari fajar hingga matahari terbenam. Pada masa ini banyak orang mencari Tuhan dengan cara yang tidak mereka lakukan pada bulan-bulan lainnya. Karena itu, inilah waktu yang sangat baik untuk meminta Tuhan menyatakan diri-Nya dan kebenaran-Nya kepada mereka.

> "Apabila kamu mencari Aku, kamu akan menemukan Aku; apabila kamu menanyakan Aku dengan segenap hati." (Yeremia 29:13)

Doa juga mengubah Anda: saat Anda berdoa bagi umat Muslim, Tuhan menumbuhkan kasih Anda kepada mereka dan menarik Anda lebih dekat kepada-Nya.

## Cara kerja waktu doa Anda

- Sebelum setiap waktu doa, Anda akan menerima pengingat dengan tautan ke pokok-pokok doa hari itu.
- Gunakan waktu doa Anda untuk berada di hadirat Tuhan, dan biarkan pokok-pokok doa menuntun doa Anda.
- Pertimbangkan untuk mengajak orang lain berdoa bersama Anda.

Perlu mengubah waktu doa atau pengingat Anda?

[button: Kelola waktu doa saya]({manage_url})`
    },
    'ramadan-i.expect': {
      subject: 'Apa yang terjadi saat tiba waktunya berdoa',
      preheader: 'Pokok doa harian, pengatur waktu untuk menuntun Anda, dan beberapa saran.',
      body: `![Teropong yang memandang ke arah laut saat senja](image:looking-ahead.jpg)

Entah Anda sudah bertahun-tahun berdoa atau baru memulainya, beginilah waktu doa Anda selama Ramadan.

## Setiap waktu doa

- **Pengingat** datang sebelum setiap waktu doa, dengan tautan ke pokok-pokok doa hari itu.
- **Setiap hari memiliki pokok doanya sendiri**, berdasarkan Firman Tuhan dan berfokus pada orang-orang yang Anda doakan.
- **Pengatur waktu** di halaman doa menghitung mundur waktu doa Anda dan berbunyi saat selesai. Lima belas menit sehari, selama Ramadan, totalnya sekitar 7½ jam.

Carilah tempat yang tenang yang dapat Anda datangi lagi, senyapkan ponsel Anda, dan bawalah Alkitab Anda. Jangan terburu-buru: jika Anda berdoa lebih dari 15 menit, itu bagus sekali!

**Catatlah apa yang Tuhan lakukan.** Saat Anda berdoa, mungkin Anda melihat doa yang dijawab, merasakan damai sejahtera-Nya, menerima firman atau gambaran dari-Nya, atau menemukan kasih yang baru bagi orang-orang yang Anda doakan. Tuliskanlah, dan pertimbangkan untuk menceritakan kepada orang lain apa yang telah Tuhan lakukan.

> "Tetapi jika engkau berdoa, masuklah ke dalam kamarmu, tutuplah pintu dan berdoalah kepada Bapamu yang ada di tempat tersembunyi. Maka Bapamu yang melihat yang tersembunyi akan membalasnya kepadamu." (Matius 6:6)

[button: Buka halaman doa saya]({pray_url})`
    },
    'ramadan-i.invite': {
      subject: 'Siapa yang bisa berdoa bersama Anda?',
      preheader: 'Setiap orang yang bergabung menambah doa yang naik ke hadapan Tuhan.',
      body: `![Sahabat-sahabat berdiri bersama di lereng bukit saat matahari terbenam](image:friends-together.jpg)

Terima kasih telah berdoa bersama {site} selama Ramadan ini. Maukah Anda mengajak seseorang untuk berdoa bersama Anda?

Dalam Kitab Wahyu, doa umat Tuhan naik ke hadapan takhta-Nya seperti kemenyan. Setiap orang yang Anda ajak menambah persembahan itu.

> "…masing-masing memegang satu kecapi dan satu cawan emas, penuh dengan kemenyan: itulah doa orang-orang kudus." (Wahyu 5:8)

**Tanyakan kepada Tuhan siapa yang bisa Anda ajak.** Lihat apakah Dia mengingatkan Anda pada seseorang:

- teman dan keluarga
- gereja atau kelompok kecil Anda
- rekan kerja atau teman sekolah dan kuliah Anda

Masih mencari ide? [Daftar 100](${LIST_OF_100_URL}) dari Zúme menolong Anda menuliskan orang-orang yang Tuhan tempatkan di sekitar Anda.

Ceritakan kepada mereka mengapa Anda mendaftar, dan kirimkan tautannya agar mereka juga bisa mendaftar. Mengajak orang lain berdoa adalah bagian dari menjadi murid yang memuridkan.

[button: Ajak seseorang berdoa]({share_url})`
    },
    'ramadan-i.ready': {
      subject: 'Ramadan dimulai dua hari lagi',
      preheader: 'Beberapa hal yang perlu dilakukan sebelum waktu doa pertama Anda.',
      body: `![Tangan yang sedang menulis di buku jurnal](image:journal.jpg)

Ramadan dimulai pada {starts_on}. Beberapa hal yang perlu dilakukan sebelum waktu doa pertama Anda:

- **Periksa waktu doa Anda**, dan tambahkan ke kalender Anda.
- **Pilih tempat Anda:** tempat yang tenang yang dapat Anda datangi setiap kali.
- **Mintalah kepada Tuhan** untuk mempersiapkan hati Anda, dan hati orang-orang yang Anda doakan.

> "Bertekunlah dalam doa dan dalam pada itu berjaga-jagalah sambil mengucap syukur." (Kolose 4:2)

[button: Kelola waktu doa saya]({manage_url})`
    },
    'ramadan-i.together': {
      subject: 'Berdoa bersama',
      preheader: 'Anda mendaftar untuk berdoa sendiri. Inilah alasan untuk juga berdoa bersama orang lain.',
      body: `![Tangan beberapa orang yang berbeda bertumpu bersama di atas meja](image:hands-together.jpg)

Anda mungkin mendaftar untuk berdoa sendiri. Pernahkah Anda berpikir untuk juga berdoa bersama orang lain selama Ramadan ini?

Berdoa bersama menolong Anda untuk tetap bertekun, dan menunjukkan kepada orang lain cara berdoa. Begitulah murid memuridkan orang lain: bukan hanya dengan berdoa, tetapi dengan menolong orang lain berdoa.

## Tiga cara untuk memulai

- **Sambil makan atau minum kopi:** doakan pokok-pokok doa hari itu bersama teman, rekan kerja, atau keluarga Anda.
- **Bersama kelompok kecil atau gereja Anda:** bagikan pokok-pokok doa dan doakan orang-orang yang didoakan oleh kampanye Anda.
- **Secara daring:** ajak orang lain ikut panggilan video singkat untuk berdoa bersama, sekali saja atau setiap minggu selama Ramadan.

> "Sebab di mana dua atau tiga orang berkumpul dalam nama-Ku, di situ Aku ada di tengah-tengah mereka." (Matius 18:20)

[button: Buka halaman doa saya]({pray_url})`
    },
    'ramadan-i.beyond': {
      subject: 'Doa tidak berhenti saat Ramadan berakhir',
      preheader: 'Cara untuk terus berdoa, dan terus bertumbuh dalam doa.',
      body: `![Tangan yang sedang menulis di buku jurnal](image:journal.jpg)

Terima kasih telah berdoa sepanjang Ramadan bersama {site}. Tuhan telah mendengar setiap doa Anda.

Doa bagi bangsa-bangsa tidak harus berhenti di sini:

- **Pertahankan waktu doa Anda.** Kebiasaan yang telah Anda bangun adalah sebuah karunia. Tetaplah berdoa pada jam yang sama setiap hari, bagi orang-orang yang sama.
- **Ikuti kampanye lain.** Kampanye doa berlangsung sepanjang tahun, bagi suku bangsa, tempat, dan peristiwa.
- **Teruslah bertumbuh dalam doa.** Siklus Doa menuntun Anda melalui 12 cara berdoa yang diajarkan Alkitab, masing-masing lima menit. Gunakan untuk diri Anda sendiri, dan bagikan kepada seseorang yang sedang Anda tolong untuk mengikut Yesus.

> "Tetaplah berdoa." (1 Tesalonika 5:17)

[button: Coba Siklus Doa](${PRAYER_CYCLE_URL})`
    },

    // ── General intercessor ──
    'general-i.why': {
      subject: 'Doa Anda berarti',
      preheader: 'Apa yang terjadi saat Anda berdoa, dan cara kerja waktu doa Anda.',
      body: `![Orang-orang menyembah dengan tangan terangkat](image:crowd-worship.jpg)

Terima kasih telah mendaftar untuk berdoa bersama {campaign}. Kami akan mengirimkan beberapa email singkat untuk menolong Anda bersiap berdoa.

Saat Anda berdoa, Tuhan bekerja di dalam orang-orang dan tempat-tempat yang Anda doakan. Dia juga bekerja di dalam diri Anda: mendoakan orang lain menumbuhkan kasih Anda kepada mereka dan menarik Anda lebih dekat kepada-Nya.

> "Pertama-tama aku menasihatkan: Naikkanlah permohonan, doa syafaat dan ucapan syukur untuk semua orang." (1 Timotius 2:1)

## Cara kerja waktu doa Anda

- Sebelum setiap waktu doa, Anda akan menerima pengingat dengan tautan ke pokok-pokok doa untuk waktu itu.
- Gunakan waktu doa Anda untuk berada di hadirat Tuhan, dan biarkan pokok-pokok doa menuntun doa Anda.
- Pertimbangkan untuk mengajak orang lain berdoa bersama Anda.

Perlu mengubah waktu doa atau pengingat Anda?

[button: Kelola waktu doa saya]({manage_url})`
    },
    'general-i.expect': {
      subject: 'Memaksimalkan waktu doa Anda',
      preheader: 'Beberapa hal yang menolong, dan mengapa perlu mencatat apa yang Tuhan lakukan.',
      body: `![Teropong yang memandang ke arah laut saat senja](image:looking-ahead.jpg)

Entah Anda sudah bertahun-tahun berdoa atau baru memulainya, beberapa hal ini dapat menolong.

## Kunci waktu doa yang baik

- Carilah tempat yang tenang yang dapat Anda datangi setiap kali.
- Matikan notifikasi ponsel Anda.
- Bawalah Alkitab Anda, dan bacalah ayat-ayat dalam pokok doa dengan perlahan.
- Jangan terburu-buru. Jika Anda berdoa lebih lama dari rencana, itu bagus sekali!

**Catatlah apa yang Tuhan lakukan.** Saat Anda berdoa, mungkin Anda melihat doa yang dijawab, merasakan damai sejahtera-Nya, menerima firman atau gambaran dari-Nya, atau menemukan kasih yang baru bagi orang-orang yang Anda doakan. Tuliskanlah, dan pertimbangkan untuk menceritakan kepada orang lain apa yang telah Tuhan lakukan.

> "Tetapi jika engkau berdoa, masuklah ke dalam kamarmu, tutuplah pintu dan berdoalah kepada Bapamu yang ada di tempat tersembunyi. Maka Bapamu yang melihat yang tersembunyi akan membalasnya kepadamu." (Matius 6:6)

[button: Buka halaman doa saya]({pray_url})`
    },
    'general-i.invite': {
      subject: 'Siapa yang bisa berdoa bersama Anda?',
      preheader: 'Setiap orang yang bergabung menambah doa yang naik ke hadapan Tuhan.',
      body: `![Sahabat-sahabat berdiri bersama di lereng bukit saat matahari terbenam](image:friends-together.jpg)

Terima kasih telah berdoa bersama {campaign}. Maukah Anda mengajak seseorang untuk berdoa bersama Anda?

Dalam Kitab Wahyu, doa umat Tuhan naik ke hadapan takhta-Nya seperti kemenyan. Setiap orang yang Anda ajak menambah persembahan itu.

> "…masing-masing memegang satu kecapi dan satu cawan emas, penuh dengan kemenyan: itulah doa orang-orang kudus." (Wahyu 5:8)

**Tanyakan kepada Tuhan siapa yang bisa Anda ajak.** Lihat apakah Dia mengingatkan Anda pada seseorang:

- teman dan keluarga
- gereja atau kelompok kecil Anda
- rekan kerja atau teman sekolah dan kuliah Anda

Jika belum ada nama yang terlintas, [Daftar 100](${LIST_OF_100_URL}) dari Zúme menolong Anda menuliskan orang-orang yang Tuhan tempatkan di sekitar Anda.

Ceritakan kepada mereka mengapa Anda mendaftar, dan kirimkan tautannya agar mereka juga bisa mendaftar. Mengajak orang lain berdoa adalah bagian dari menjadi murid yang memuridkan.

[button: Ajak seseorang berdoa]({share_url})`
    },
    'general-i.together': {
      subject: 'Berdoa bersama',
      preheader: 'Anda mendaftar untuk berdoa sendiri. Inilah alasan untuk juga berdoa bersama orang lain.',
      body: `![Tangan beberapa orang yang berbeda bertumpu bersama di atas meja](image:hands-together.jpg)

Anda mungkin mendaftar untuk berdoa sendiri. Pernahkah Anda berpikir untuk juga berdoa bersama orang lain?

Berdoa bersama menolong Anda untuk tetap bertekun, dan menunjukkan kepada orang lain cara berdoa. Begitulah murid memuridkan orang lain: bukan hanya dengan berdoa, tetapi dengan menolong orang lain berdoa.

## Tiga cara untuk memulai

- **Sambil makan atau minum kopi:** doakan pokok-pokok doa bersama teman, rekan kerja, atau keluarga Anda.
- **Bersama kelompok kecil atau gereja Anda:** bagikan pokok-pokok doa dan doakan orang-orang yang didoakan oleh kampanye Anda.
- **Secara daring:** ajak orang lain ikut panggilan video singkat untuk berdoa bersama, sekali saja atau setiap minggu.

> "Sebab di mana dua atau tiga orang berkumpul dalam nama-Ku, di situ Aku ada di tengah-tengah mereka." (Matius 18:20)

[button: Buka halaman doa saya]({pray_url})`
    },
    'general-i.deeper': {
      subject: 'Bertumbuh dalam doa',
      preheader: 'Satu cara untuk terus bertumbuh dalam doa.',
      body: `![Tangan yang sedang menulis di buku jurnal](image:journal.jpg)

Terima kasih telah berdoa bersama {campaign}. Tuhan telah mendengar setiap doa Anda.

Inilah satu cara untuk terus bertumbuh dalam doa: **Siklus Doa** menuntun Anda melalui 12 cara berdoa yang diajarkan Alkitab, masing-masing lima menit. Di akhir, Anda sudah berdoa selama satu jam. Gunakan untuk diri Anda sendiri, dan bagikan kepada seseorang yang sedang Anda tolong untuk mengikut Yesus.

> "Tuhan, ajarlah kami berdoa, sama seperti yang diajarkan Yohanes kepada murid-muridnya." (Lukas 11:1)

[button: Coba Siklus Doa](${PRAYER_CYCLE_URL})`
    },

    // ── Ramadan champion ──
    'ramadan-c.welcome': {
      subject: 'Selamat datang, pemimpin kampanye doa',
      preheader: 'Terima kasih telah memulai kampanye Ramadan. Inilah cara mempersiapkannya.',
      body: `![Seorang pria menyembah dengan tangan terangkat](image:worship-hands.jpg)

::: goal people
Terima kasih telah memulai kampanye Ramadan di {site}! Anda telah bergabung dengan para pemimpin kampanye di seluruh dunia yang mengajak orang-orang berdoa bagi umat Muslim selama Ramadan.
:::

::: goal prayer_time
Terima kasih telah memulai kampanye Ramadan di {site}! Anda telah bergabung dengan para pemimpin kampanye di seluruh dunia yang menghimpun doa berjam-jam setiap hari bagi umat Muslim selama Ramadan.
:::

::: goal coverage
Terima kasih telah memulai kampanye Ramadan di {site}! Anda telah bergabung dengan para pemimpin kampanye di seluruh dunia yang mengajak orang-orang berdoa 24/7 bagi umat Muslim selama Ramadan.
:::

Sebagai pemimpin kampanye, Anda bukan sekadar mengajak orang berdoa: Anda menolong orang lain belajar berdoa. Itulah pemuridan, dan itulah inti dari Prayer.Tools.

## Langkah awal

1. **Halaman depan Anda.** Inilah halaman yang Anda bagikan. Tambahkan visi Anda dan sebuah foto di [Landing page]({landing_url}).
2. **Bahan doa Anda.** Inilah pokok-pokok doa yang akan dilihat para pendoa Anda setiap kali mereka berdoa. Prayer.Tools menyediakan bahan untuk 30 hari Ramadan. Jika bahan tahun ini belum terlihat, bahan itu masih sedang disiapkan. Anda juga dapat menambahkan bahan sendiri di [Content]({content_url}).
3. **Tim Anda.** Ajak orang-orang untuk membantu Anda di [Team]({team_url}).
4. **Daftarlah untuk berdoa sendiri** di [halaman kampanye Anda]({campaign_url}). Anda akan menerima email yang sama dengan yang diterima para pendoa Anda, dan Anda dapat melihat semuanya di [Email series]({email_series_url}).

Kampanye Anda juga dapat ditampilkan dalam bahasa lain: aktifkan di [Settings]({settings_url}), pada bagian Languages and time zone.

> "Karena itu mintalah kepada tuan yang empunya tuaian, supaya Ia mengirimkan pekerja-pekerja untuk tuaian itu." (Matius 9:38)

[button: Buka situs Anda]({site_admin_url})`
    },
    'ramadan-c.mobilize': {
      subject: 'Mengajak orang berdoa',
      preheader: 'Kenalan Anda sendiri adalah awal yang baik. Inilah cara menjangkau lebih luas.',
      body: `![Orang-orang menyembah dengan tangan terangkat](image:crowd-worship.jpg)

Setelah halaman depan Anda siap, inilah saatnya mengajak orang berdoa bagi orang-orang Muslim yang Tuhan taruh di hati Anda.

::: goal people
**Tentukan angka Anda.** Kampanye Anda menghitung berapa banyak orang yang mendaftar untuk berdoa. Saat mengajak orang, beri tahu mereka berapa banyak yang Anda targetkan: angka yang jelas menolong mereka melihat bahwa mereka bagian dari sesuatu yang lebih besar.
:::

::: goal prayer_time
**Pikirkan dalam hitungan jam doa.** Kampanye Anda menjumlahkan berapa banyak waktu doa yang disanggupi orang setiap hari. Setiap waktu doa berarti: empat orang yang masing-masing berdoa 15 menit menghasilkan satu jam doa sehari.
:::

::: goal coverage
**Berapa banyak orang yang Anda perlukan?** Dibutuhkan 96 orang yang berdoa 15 menit sehari untuk mengisi seluruh 24 jam. Beberapa jam sulit diisi, terutama tengah malam ketika sebagian besar pendoa Anda tinggal di satu wilayah, jadi targetkan sekitar 200 orang. Carilah juga jaringan di zona waktu lain, misalnya gereja di belahan dunia lain.
:::

Mengajak kenalan Anda sendiri adalah awal yang baik, tetapi biasanya itu belum cukup untuk mengisi sebuah kampanye. Mintalah para pendeta, misionaris, dan teman untuk mengajak jaringan mereka juga.

## Siapa saja yang ada dalam daftar Anda?

::: goal people, prayer_time
- Orang-orang yang pernah berdoa bersama Anda
- Gereja atau kelompok kecil Anda
- Lembaga misi, pelayanan, dan jaringan doa
- Teman dan mitra di negara lain
:::

::: goal coverage
- Orang-orang yang pernah berdoa bersama Anda
- Gereja atau kelompok kecil Anda
- Lembaga misi, pelayanan, dan jaringan doa
- Teman dan mitra di negara lain, yang dapat berdoa saat di tempat Anda sedang malam
:::

Masih mencari ide? [Daftar 100](${LIST_OF_100_URL}) dari Zúme menolong Anda menuliskan semua orang yang Tuhan tempatkan di sekitar Anda.

**Ceritakan sebuah kisah saat Anda mengajak.** Kisah tentang saat Tuhan menjawab doa menolong orang melihat mengapa hal ini penting. Arahkan mereka ke halaman depan Anda, mintalah mereka mendaftar untuk berdoa 15 menit sehari selama Ramadan, dan mintalah mereka mengajak orang lain juga.

> "Dan marilah kita saling memperhatikan supaya kita saling mendorong dalam kasih dan dalam pekerjaan baik." (Ibrani 10:24)

[button: Buka halaman depan Anda]({landing_url})`
    },
    'ramadan-c.team': {
      subject: 'Jangan melakukannya sendirian',
      preheader: 'Empat orang yang dapat membantu Anda memimpin kampanye Ramadan.',
      body: `![Tangan beberapa orang yang berbeda bertumpu bersama di atas meja](image:hands-together.jpg)

Anda tidak perlu memimpin kampanye Ramadan Anda sendirian. Carilah orang-orang yang dapat membantu:

- **Penggerak gereja:** siapa di gereja Anda yang dapat menggerakkan orang untuk berdoa?
- **Pembuat konten:** siapa yang dapat membuat foto atau video tentang orang-orang yang Anda doakan?
- **Pendamping teknis:** siapa yang dapat membantu pendoa yang mengalami kesulitan?
- **Pembantu penerjemahan:** siapa yang dapat membantu bahan doa dalam bahasa lain?

Ajak mereka di [Team]({team_url}). Mereka akan dapat membantu mengurus halaman depan, bahan doa, dan email.

**Doakan para pendoa Anda setiap hari**, agar Tuhan bekerja di hati mereka melalui kampanye ini.

> "Harun dan Hur menopang kedua belah tangannya, seorang di sisi yang satu, seorang di sisi yang lain, sehingga tangannya tidak bergerak sampai matahari terbenam." (Keluaran 17:12)

[button: Ajak tim Anda]({team_url})`
    },
    'ramadan-c.multiply': {
      subject: 'Siapa lagi yang dapat memimpin kampanye Ramadan?',
      preheader: 'Bagikan Prayer.Tools kepada seseorang yang memiliki beban bagi suatu suku bangsa Muslim.',
      body: `![Sahabat-sahabat berdiri bersama di lereng bukit saat matahari terbenam](image:friends-together.jpg)

Apakah Anda mengenal seseorang yang memiliki beban di hatinya bagi suatu suku bangsa atau tempat Muslim? Mereka juga dapat memimpin kampanye doa Ramadan sendiri.

Ceritakan kepada mereka bagaimana pengalaman Anda memimpin kampanye, dan bagikan Prayer.Tools kepada mereka hari ini: [prayer.tools](https://prayer.tools)

> "Apa yang telah engkau dengar dari padaku di depan banyak saksi, percayakanlah itu kepada orang-orang yang dapat dipercayai, yang juga cakap mengajar orang lain." (2 Timotius 2:2)`
    },
    'ramadan-c.gaps': {
      subject: 'Satu minggu lagi',
      preheader: 'Lihat seberapa dekat Anda dengan target, dan cara mencapainya.',
      body: `![Tangan memegang bola dunia di bawah cahaya matahari sore](image:globe-in-hand.jpg)

Ramadan dimulai pada {starts_on}. Inilah cara memanfaatkan minggu terakhir sebaik-baiknya.

::: goal people
**Lihat seberapa dekat Anda dengan target.** [Stats]({stats_url}) menunjukkan berapa banyak orang yang sudah mendaftar sejauh ini, dibandingkan dengan target Anda.

## Capai target Anda

- Mintalah setiap orang yang sudah mendaftar untuk mengajak satu orang lagi.
- Mintalah sebuah kelompok kecil atau gereja untuk mendaftar bersama-sama.
- Bagikan halaman depan Anda sekali lagi, dan sebutkan berapa banyak orang lagi yang Anda perlukan.
:::

::: goal prayer_time
**Lihat seberapa dekat Anda dengan target.** [Stats]({stats_url}) menunjukkan berapa banyak waktu doa yang disanggupi orang setiap hari, dibandingkan dengan target Anda.

## Capai target Anda

- Mintalah setiap orang yang sudah mendaftar untuk mengajak satu orang lagi. Setiap waktu doa yang baru menambah jumlahnya.
- Mintalah sebuah kelompok kecil atau gereja untuk mengambil satu jam sehari bersama-sama.
- Bagikan halaman depan Anda sekali lagi, dan sebutkan berapa banyak doa yang masih dibutuhkan.
:::

::: goal coverage
**Lihat jam mana yang masih kosong.** [Stats]({stats_url}) menunjukkan jam-jam mana dalam sehari yang sudah ada pendoanya, dan mana yang masih kosong. Tengah malam biasanya paling sulit diisi.

## Isi jam yang kosong

- Mintalah seseorang di luar negeri untuk mengisi jam malam Anda. Di tempat mereka, saat itu siang hari.
- Mintalah sebuah kelompok kecil atau gereja untuk mengambil satu blok jam bersama-sama.
- Bagikan halaman depan Anda sekali lagi, dan sebutkan jam-jam yang masih kosong.
:::

**Persiapkan para pendoa Anda.** Kirimkan catatan singkat dari [Email]({email_url}) kepada setiap orang yang sudah mendaftar: ucapkan terima kasih, ingatkan kapan kampanye dimulai, dan mintalah mereka mengajak satu orang lagi.

> "Di atas tembok-tembokmu, hai Yerusalem, telah Kutempatkan pengintai-pengintai. Sepanjang hari dan sepanjang malam, mereka tidak akan pernah berdiam diri." (Yesaya 62:6)

[button: Buka Stats]({stats_url})`
    },
    'ramadan-c.keep-going': {
      subject: 'Doa terus berlanjut setelah Ramadan',
      preheader: 'Apa yang diterima para pendoa Anda saat Ramadan berakhir, dan apa langkah selanjutnya.',
      body: `![Teropong yang memandang ke arah laut saat senja](image:looking-ahead.jpg)

Ramadan berakhir seminggu lagi. Pikirkan sejak sekarang bagaimana orang-orang yang berdoa bersama Anda dapat terus berdoa setelah Ramadan selesai.

Saat sebuah kampanye berakhir, setiap orang yang berdoa menerima email ucapan terima kasih: berapa kali mereka berdoa, pesan Anda, dan satu tombol. Halaman kampanye kemudian mengajak mereka membagikan kisah tentang apa yang Tuhan lakukan.

## Sebelum Ramadan berakhir

- **Tulis pesan terima kasih Anda.** Di [Campaigns]({campaigns_url}), buka kampanyenya dan isi kolom Thank-you message.
- **Pilih langkah selanjutnya.** Tombol itu dapat mengajak mereka ke kampanye Anda berikutnya, atau mengarahkan mereka ke gereja Anda, sebuah kelompok, atau gerakan doa lainnya.
- **Rencanakan untuk membagikan kisah-kisah** yang dikirimkan orang.

Prayer.Tools ada untuk pemuridan melalui doa. Doa mengubah orang dan tempat yang kita doakan, dan doa juga mengubah kita saat kita berdoa.

> "Janganlah kita jemu-jemu berbuat baik, karena apabila sudah datang waktunya, kita akan menuai, jika kita tidak menjadi lemah." (Galatia 6:9)

[button: Tulis pesan terima kasih Anda]({campaigns_url})`
    },
    'ramadan-c.beyond': {
      subject: 'Terima kasih telah memimpin doa selama Ramadan ini',
      preheader: 'Kisah Anda, dan apa yang bisa dilakukan selanjutnya.',
      body: `![Masjidilharam di Mekah](image:mecca.jpg)

Terima kasih telah memimpin doa selama Ramadan ini bersama {site}. Hanya Tuhan yang tahu semua yang telah dikerjakan melalui doa-doa itu.

**Kami ingin sekali mendengar kisah Anda.** Balas email ini dan ceritakan kepada kami bagaimana jalannya.

## Apa yang bisa dilakukan selanjutnya

- **Kampanye singkat seputar Iduladha**, sekitar dua bulan setelah Ramadan.
- **Kampanye berkelanjutan**, di mana para pendoa Anda tetap mempertahankan waktu doa mereka dan Anda menuliskan pokok-pokok doa bagi mereka.
- **Kampanye orang lain pada Ramadan berikutnya.** Bagikan Prayer.Tools kepada seseorang yang dapat memimpinnya: [prayer.tools](https://prayer.tools)

> "Ceritakanlah kemuliaan-Nya di antara bangsa-bangsa dan perbuatan-perbuatan-Nya yang ajaib di antara segala suku bangsa." (Mazmur 96:3)

[button: Mulai kampanye baru]({campaigns_url})`
    },

    // ── General champion ──
    'general-c.welcome': {
      subject: 'Selamat datang, pemimpin kampanye doa',
      preheader: 'Terima kasih telah memulai {campaign}. Inilah cara mempersiapkannya.',
      body: `![Seorang pria menyembah dengan tangan terangkat](image:worship-hands.jpg)

Terima kasih telah memulai {campaign}! Anda telah bergabung dengan para pemimpin kampanye di seluruh dunia yang mengajak orang-orang berdoa bagi suku bangsa, tempat, dan peristiwa.

Sebagai pemimpin kampanye, Anda bukan sekadar mengajak orang berdoa: Anda menolong orang lain belajar berdoa. Itulah pemuridan, dan itulah inti dari Prayer.Tools.

## Langkah awal

1. **Halaman depan Anda.** Inilah halaman yang Anda bagikan. Tambahkan visi Anda dan sebuah foto di [Landing page]({landing_url}).
2. **Bahan doa Anda.** Inilah pokok-pokok doa yang akan dilihat para pendoa Anda setiap kali mereka berdoa. Tulis sendiri atau gunakan pustaka di [Content]({content_url}).
3. **Tim Anda.** Ajak orang-orang untuk membantu Anda di [Team]({team_url}).
4. **Daftarlah untuk berdoa sendiri** di [halaman kampanye Anda]({campaign_url}). Anda akan menerima email yang sama dengan yang diterima para pendoa Anda, dan Anda dapat melihat semuanya di [Email series]({email_series_url}).

Kampanye Anda juga dapat ditampilkan dalam bahasa lain: aktifkan di [Settings]({settings_url}), pada bagian Languages and time zone.

> "Karena itu mintalah kepada tuan yang empunya tuaian, supaya Ia mengirimkan pekerja-pekerja untuk tuaian itu." (Matius 9:38)

[button: Buka situs Anda]({site_admin_url})`
    },
    'general-c.mobilize': {
      subject: 'Mengajak orang berdoa',
      preheader: 'Kenalan Anda sendiri adalah awal yang baik. Inilah cara menjangkau lebih luas.',
      body: `![Orang-orang menyembah dengan tangan terangkat](image:crowd-worship.jpg)

Setelah halaman depan Anda siap, inilah saatnya mengajak orang berdoa.

Mengajak kenalan Anda sendiri adalah awal yang baik, tetapi biasanya itu belum cukup untuk mengisi sebuah kampanye. Mintalah para pendeta, misionaris, dan teman untuk mengajak jaringan mereka juga.

## Siapa saja yang ada dalam daftar Anda?

::: goal people, prayer_time
- Orang-orang yang pernah berdoa bersama Anda
- Gereja atau kelompok kecil Anda
- Lembaga misi, pelayanan, dan jaringan doa
- Teman dan mitra di negara lain
:::

::: goal coverage
- Orang-orang yang pernah berdoa bersama Anda
- Gereja atau kelompok kecil Anda
- Lembaga misi, pelayanan, dan jaringan doa
- Teman dan mitra di negara lain, yang dapat berdoa saat di tempat Anda sedang malam
:::

Masih mencari ide? [Daftar 100](${LIST_OF_100_URL}) dari Zúme menolong Anda menuliskan semua orang yang Tuhan tempatkan di sekitar Anda.

**Ceritakan sebuah kisah saat Anda mengajak.** Kisah tentang saat Tuhan menjawab doa menolong orang melihat mengapa hal ini penting. Arahkan mereka ke halaman depan Anda, mintalah mereka mendaftar untuk satu waktu doa, dan mintalah mereka mengajak orang lain juga.

> "Dan marilah kita saling memperhatikan supaya kita saling mendorong dalam kasih dan dalam pekerjaan baik." (Ibrani 10:24)

[button: Buka halaman depan Anda]({landing_url})`
    },
    'general-c.team': {
      subject: 'Jangan melakukannya sendirian',
      preheader: 'Empat orang yang dapat membantu Anda memimpin kampanye Anda.',
      body: `![Tangan beberapa orang yang berbeda bertumpu bersama di atas meja](image:hands-together.jpg)

Anda tidak perlu memimpin {campaign} sendirian. Carilah orang-orang yang dapat membantu:

- **Penggerak gereja:** siapa di gereja Anda yang dapat menggerakkan orang untuk berdoa?
- **Pembuat konten:** siapa yang dapat membuat foto atau video tentang orang-orang yang Anda doakan?
- **Pendamping teknis:** siapa yang dapat membantu pendoa yang mengalami kesulitan?
- **Pembantu penerjemahan:** siapa yang dapat membantu bahan doa dalam bahasa lain?

Ajak mereka di [Team]({team_url}). Mereka akan dapat membantu mengurus halaman depan, bahan doa, dan email.

**Doakan para pendoa Anda setiap hari**, agar Tuhan bekerja di hati mereka melalui kampanye ini.

> "Harun dan Hur menopang kedua belah tangannya, seorang di sisi yang satu, seorang di sisi yang lain, sehingga tangannya tidak bergerak sampai matahari terbenam." (Keluaran 17:12)

[button: Ajak tim Anda]({team_url})`
    },
    'general-c.anticipate': {
      subject: 'Doa terus berlanjut',
      preheader: 'Apa yang diterima para pendoa Anda saat kampanye berakhir, dan apa langkah selanjutnya.',
      body: `![Teropong yang memandang ke arah laut saat senja](image:looking-ahead.jpg)

Pikirkan sejak sekarang bagaimana orang-orang yang berdoa bersama {campaign} dapat terus berdoa setelah kampanye itu berakhir.

Saat sebuah kampanye berakhir, setiap orang yang berdoa menerima email ucapan terima kasih: berapa kali mereka berdoa, pesan Anda, dan satu tombol. Halaman kampanye kemudian mengajak mereka membagikan kisah tentang apa yang Tuhan lakukan.

## Sebelum kampanye berakhir

- **Tulis pesan terima kasih Anda.** Di [Campaigns]({campaigns_url}), buka kampanyenya dan isi kolom Thank-you message.
- **Pilih langkah selanjutnya.** Tombol itu dapat mengajak mereka ke kampanye Anda berikutnya, atau mengarahkan mereka ke gereja Anda, sebuah kelompok, atau gerakan doa lainnya.
- **Rencanakan untuk membagikan kisah-kisah** yang dikirimkan orang.

Prayer.Tools ada untuk pemuridan melalui doa. Doa mengubah orang dan tempat yang kita doakan, dan doa juga mengubah kita saat kita berdoa.

> "Janganlah kita jemu-jemu berbuat baik, karena apabila sudah datang waktunya, kita akan menuai, jika kita tidak menjadi lemah." (Galatia 6:9)

[button: Tulis pesan terima kasih Anda]({campaigns_url})`
    },
    'general-c.multiply': {
      subject: 'Siapa lagi yang dapat memimpin sebuah kampanye?',
      preheader: 'Bagikan Prayer.Tools kepada seseorang yang memiliki beban bagi suatu suku bangsa atau tempat.',
      body: `![Sahabat-sahabat berdiri bersama di lereng bukit saat matahari terbenam](image:friends-together.jpg)

Terima kasih telah memimpin doa bersama {campaign}. Hanya Tuhan yang tahu semua yang telah dikerjakan melalui doa-doa itu.

Apakah Anda mengenal seseorang yang memiliki beban di hatinya bagi suatu suku bangsa, tempat, atau peristiwa? Mereka juga dapat memimpin kampanye doa. Ceritakan kepada mereka bagaimana pengalaman Anda memimpin {campaign}, dan bagikan Prayer.Tools kepada mereka hari ini: [prayer.tools](https://prayer.tools)

**Kami ingin sekali mendengar kisah Anda.** Balas email ini dan ceritakan kepada kami bagaimana jalannya.

> "Apa yang telah engkau dengar dari padaku di depan banyak saksi, percayakanlah itu kepada orang-orang yang dapat dipercayai, yang juga cakap mengajar orang lain." (2 Timotius 2:2)`
    }
  }
}

export default id
