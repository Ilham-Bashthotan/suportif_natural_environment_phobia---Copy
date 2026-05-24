import 'package:get/get.dart';

class PsychoeducationController extends GetxController {
  // Menyimpan modul yang sedang aktif dibaca oleh pengguna (null jika di halaman list)
  final rxSelectedModule = Rxn<Map<String, String>>();
  Map<String, String>? get selectedModule => rxSelectedModule.value;

  // Kumpulan modul edukasi luring komprehensif
  final List<Map<String, String>> modules = [
    {
      'id': 'acrophobia',
      'title': 'ACROPHOBIA — Takut Ketinggian',
      'readTime': '3 Menit Baca',
      'description':
          'Acrophobia adalah rasa takut berlebihan terhadap tempat tinggi, seperti gedung bertingkat, jembatan, rooftop, lift kaca, atau jurang. Ketakutan ini bisa muncul bahkan ketika seseorang berada di tempat yang sebenarnya aman secara objektif.',
      'reaction':
          '''Saat melihat atau membayangkan berada di ketinggian, otak menganggap situasi tersebut sebagai ancaman nyata. Akibatnya, tubuh langsung masuk ke mode waspada dan memunculkan berbagai reaksi fisik maupun emosional.

Banyak orang dengan acrophobia memilih untuk menghindari situasi yang memicu rasa takut. Namun, jika penghindaran dilakukan terus-menerus, otak akan semakin memperkuat anggapan bahwa ketinggian berbahaya, sehingga rasa takut justru dapat tumbuh semakin kuat dari waktu ke waktu.''',
      'symptoms':
          '''Gejala yang sering muncul meliputi:
- Pusing atau merasa kehilangan keseimbangan
- Jantung berdebar lebih cepat dari biasanya
- Tangan dan kaki gemetar
- Napas terasa pendek dan berat
- Tubuh terasa tegang dan kaku
- Muncul dorongan kuat untuk segera menjauh dari tempat tinggi''',
      'management':
          'Kabar baiknya, acrophobia adalah kondisi yang dapat dikelola. Langkah yang bisa kamu mulai lakukan secara mandiri antara lain: berlatih teknik relaksasi pernapasan untuk menenangkan respons tubuh saat rasa takut muncul, dan menjalani latihan paparan bertahap, yaitu memperkenalkan diri pada stimulus ketinggian dari yang paling ringan terlebih dahulu, kemudian secara perlahan meningkat sesuai kesiapan. Kedua pendekatan ini tersedia sebagai panduan dalam aplikasi ini. Jika gejalamu terasa berat atau mengganggu aktivitas sehari-hari secara signifikan, langkah selanjutnya adalah berkonsultasi dengan psikolog atau psikiater.',
    },
    {
      'id': 'thalassophobia',
      'title': 'THALASSOPHOBIA — Takut Laut Dalam',
      'readTime': '4 Menit Baca',
      'description':
          'Thalassophobia adalah rasa takut berlebihan terhadap laut dalam, ombak besar, atau area bawah laut yang gelap dan tidak terlihat jelas. Ketakutan ini biasanya muncul karena laut terasa luas, dalam, dan sulit diprediksi (sebagian orang merasa tidak nyaman justru karena tidak bisa melihat apa yang ada di bawah permukaan air).',
      'reaction':
          '''Ketika berhadapan dengan stimulus tersebut, otak mulai membayangkan kemungkinan bahaya yang tidak terlihat, sehingga tubuh merespons dengan kecemasan meskipun sebenarnya tidak ada ancaman nyata.

Pada beberapa kasus, rasa takut dapat muncul hanya karena melihat gambar laut, mendengar suara ombak, atau menonton video bawah laut. Jika terus dihindari, otak akan semakin sensitif terhadap hal-hal yang berhubungan dengan laut, dan ambang pemicu rasa takut bisa semakin rendah.''',
      'symptoms':
          '''Gejala yang umum muncul antara lain:
- Jantung berdetak lebih cepat
- Tubuh merinding atau bulu kuduk berdiri
- Napas terasa berat dan sesak
- Perasaan tidak nyaman saat melihat hamparan laut yang luas
- Mual atau pusing
- Dorongan kuat untuk menjauh dari air atau pantai''',
      'management':
          'Untuk mulai mengelolanya secara mandiri, kamu dapat berlatih teknik relaksasi pernapasan untuk menstabilkan respons tubuh saat rasa takut muncul, serta menjalani latihan paparan visual bertahap. Mulai dari gambar laut yang tenang dan tidak mengintimidasi, kemudian secara perlahan menuju stimulus yang lebih intens sesuai kesiapan. Kedua pendekatan ini tersedia sebagai panduan dalam aplikasi ini. Apabila gejala yang kamu rasakan terasa mengganggu fungsi sehari-hari, pertimbangkan untuk berkonsultasi dengan tenaga profesional kesehatan jiwa.',
    },
    {
      'id': 'astraphobia',
      'title': 'ASTRAPHOBIA — Takut Petir dan Badai',
      'readTime': '3 Menit Baca',
      'description':
          'Astraphobia adalah rasa takut berlebihan terhadap petir, guntur, hujan deras, atau badai. Ketakutan ini dapat dipicu oleh berbagai stimulus: suara keras, kilatan cahaya, suasana langit yang gelap, maupun perubahan cuaca yang terjadi secara tiba-tiba.',
      'reaction':
          '''Ketika mendengar suara petir atau melihat tanda-tanda badai mendekat, otak langsung menganggap situasi tersebut sebagai ancaman serius. Tubuh kemudian memberikan respons waspada yang membuat seseorang sulit untuk tetap tenang.

Sebagian orang dengan astraphobia juga menjadi sangat sensitif terhadap stimulus sekunder seperti suara angin kencang, langit yang mulai mendung, atau notifikasi prakiraan cuaca, karena otak sudah membentuk asosiasi antara hal-hal tersebut dengan rasa takut. Semakin sering dihindari, asosiasi ini akan semakin kuat.''',
      'symptoms':
          '''Gejala yang sering muncul meliputi:
- Kaget berlebihan terhadap suara petir, bahkan jika sudah menduga akan terjadi
- Berkeringat dingin dan gemetar
- Jantung berdebar cepat
- Sulit tidur saat hujan deras atau badai berlangsung
- Dorongan untuk segera mencari tempat berlindung
- Merasa cemas bahkan sebelum badai benar-benar terjadi''',
      'management':
          'Langkah mandiri yang dapat kamu coba adalah melatih teknik relaksasi pernapasan untuk membantu tubuh kembali tenang saat respons kecemasan muncul, serta menjalani latihan paparan bertahap menggunakan audio dan visual badai dalam kondisi yang aman dan terkontrol, dimulai dari stimulus yang paling ringan hingga secara perlahan meningkat. Pendekatan ini membantu otak belajar bahwa stimulus badai tidak selalu berarti bahaya. Kedua panduan tersebut tersedia dalam aplikasi ini. Jika gejala yang kamu alami sudah mengganggu aktivitas sehari-hari secara bermakna, jangan tunda untuk mencari bantuan dari psikolog atau psikiater.',
    }
  ];

  void selectModule(Map<String, String>? module) {
    rxSelectedModule.value = module;
  }
}
