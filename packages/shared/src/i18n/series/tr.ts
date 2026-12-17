import type { SeriesLanguage } from '../email-series'
import { LIST_OF_100_URL, PRAYER_CYCLE_URL } from './links'

const tr: SeriesLanguage = {
  common: {
    greeting: 'Merhaba {name},',
    greeting_none: 'Merhaba,',
    champion_reason: 'Bu e-postayı, Prayer.Tools üzerinde bir dua kampanyası başlattığınız için alıyorsunuz.',
    sign_off: '— {sender}'
  },
  emails: {
    // ── Ramadan intercessor ──
    'ramadan-i.why': {
      subject: 'Ramazan\'da neden dua ediyoruz',
      preheader: 'Birçok Müslümanın Tanrı\'yı her zamankinden daha çok aradığı bir ay.',
      body: `![Ellerini kaldırarak tapınan bir adam](image:worship-hands.jpg)

Bu Ramazan {site} ile dua etmek için kaydolduğunuz için teşekkür ederiz. Dua etmeye hazırlanmanıza yardımcı olacak birkaç kısa e-posta göndereceğiz.

## Ramazan'da Müslümanlar için neden dua etmeliyiz?

Ramazan orucu, İslam'ın beş şartından biridir. Yaklaşık 30 gün boyunca Müslümanlar şafaktan gün batımına kadar oruç tutar. Birçoğu bu dönemde Tanrı'yı yılın geri kalanında olmadığı kadar arar. Bu yüzden Tanrı'dan kendisini ve gerçeğini onlara açıklamasını istemek için harika bir zamandır.

> "Beni arayacaksınız, bütün yüreğinizle arayınca beni bulacaksınız." (Yeremya 29:13)

Dua etmek sizi de değiştirir: Müslümanlar için dua ettikçe Tanrı onlara olan sevginizi büyütür ve sizi kendisine yaklaştırır.

## Dua zamanlarınız nasıl işler

- Her dua zamanınızdan önce, o günün dua konularına giden bir bağlantıyla bir hatırlatma alacaksınız.
- Dua zamanınızı Tanrı'nın huzurunda geçirin ve dualarınıza yön vermesi için dua konularını kullanın.
- Başkalarını da sizinle dua etmeye davet etmeyi düşünün.

Dua zamanlarınızı veya hatırlatmalarınızı değiştirmeniz mi gerekiyor?

[button: Dua zamanlarımı yönet]({manage_url})`
    },
    'ramadan-i.expect': {
      subject: 'Dua zamanı geldiğinde sizi neler bekliyor',
      preheader: 'Her gün için dua konuları, size yol gösteren bir zamanlayıcı ve birkaç öneri.',
      body: `![Alacakaranlıkta denize bakan bir dürbün](image:looking-ahead.jpg)

İster yıllardır dua ediyor olun ister bu sizin için yeni olsun, Ramazan boyunca dua zamanlarınız şöyle olacak.

## Her dua zamanı

- **Bir hatırlatma** her dua zamanınızdan önce gelir; içinde o günün dua konularına giden bir bağlantı vardır.
- **Her günün kendi dua konuları vardır.** Bunlar Kutsal Yazılar'a dayanır ve dua ettiğiniz insanlara odaklanır.
- **Bir zamanlayıcı** dua sayfasında dua sürenizi geri sayar ve süre dolunca çalar. Günde on beş dakika, Ramazan boyunca yaklaşık 7,5 saat eder.

Her seferinde dönebileceğiniz sessiz bir yer bulun, telefonunuzu sessize alın ve Kutsal Kitap'ınızı yanınıza alın. Acele etmeyin: 15 dakikadan uzun dua ederseniz, ne güzel!

**Tanrı'nın yaptıklarını yazın.** Dua ederken bir duanın yanıtlandığını görebilir, O'nun esenliğini hissedebilir, O'ndan bir söz ya da bir görüntü alabilir veya dua ettiğiniz insanlara karşı yeni bir sevgi duyabilirsiniz. Bunu yazın ve Tanrı'nın yaptıklarını başka biriyle paylaşmayı düşünün.

> "Ama siz dua edeceğiniz zaman iç odanıza çekilip kapıyı örtün ve gizlide olan Babanız'a dua edin. Gizlilik içinde yapılanı gören Babanız sizi ödüllendirecektir." (Matta 6:6)

[button: Dua sayfamı aç]({pray_url})`
    },
    'ramadan-i.invite': {
      subject: 'Sizinle kim dua edebilir?',
      preheader: 'Katılan her kişi, Tanrı\'nın önüne yükselen dualara katkıda bulunur.',
      body: `![Gün batımında bir tepede yan yana duran arkadaşlar](image:friends-together.jpg)

Bu Ramazan {site} ile dua ettiğiniz için teşekkür ederiz. Sizinle dua etmesi için birini davet eder misiniz?

Vahiy kitabında, Tanrı halkının duaları O'nun tahtının önüne buhur gibi yükselir. Davet ettiğiniz her kişi bu sunuya katkıda bulunur.

> "Her birinin elinde birer lir ve kutsalların duaları olan buhur dolu altın taslar vardı." (Vahiy 5:8)

**Kimi davet edebileceğinizi Rab'be sorun.** Aklınıza birini getiriyor mu, bakın:

- arkadaşlar ve aile
- kiliseniz veya küçük grubunuz
- birlikte çalıştığınız ya da okuduğunuz kişiler

Hâlâ fikir mi arıyorsunuz? Zúme'nin [100 Kişilik Listesi](${LIST_OF_100_URL}), Tanrı'nın çevrenize yerleştirdiği insanları yazmanıza yardımcı olur.

Onlara neden kaydolduğunuzu anlatın ve kaydolmaları için bağlantıyı onlara da gönderin. Birini duaya davet etmek, öğrenci yetiştiren bir öğrenci olmanın parçasıdır.

[button: Birini duaya davet et]({share_url})`
    },
    'ramadan-i.ready': {
      subject: 'Ramazan\'a iki gün kaldı',
      preheader: 'İlk dua zamanınızdan önce yapabileceğiniz birkaç şey.',
      body: `![Bir deftere yazı yazan bir el](image:journal.jpg)

Ramazan {starts_on} tarihinde başlıyor. İlk dua zamanınızdan önce yapabileceğiniz birkaç şey:

- **Dua zamanlarınızı kontrol edin** ve takviminize ekleyin.
- **Yerinizi seçin:** her seferinde dönebileceğiniz sessiz bir yer.
- **Tanrı'dan isteyin:** yüreğinizi ve dua ettiğiniz insanların yüreklerini hazırlasın.

> "Kendinizi duaya verin. Duada uyanık kalın, şükredin." (Koloseliler 4:2)

[button: Dua zamanlarımı yönet]({manage_url})`
    },
    'ramadan-i.together': {
      subject: 'Birlikte dua etmek',
      preheader: 'Tek başınıza dua etmek için kaydoldunuz. Başkalarıyla da dua etmeniz için birkaç neden.',
      body: `![Bir masanın üzerinde yan yana duran farklı insanların elleri](image:hands-together.jpg)

Büyük olasılıkla tek başınıza dua etmek için kaydoldunuz. Bu Ramazan başka biriyle de dua etmeyi düşündünüz mü?

Birlikte dua etmek, devam etmenize yardım eder ve başkalarına nasıl dua edileceğini gösterir. Öğrenciler böyle öğrenci yetiştirir: yalnızca dua ederek değil, başkalarının dua etmesine yardım ederek.

## Başlamanın üç yolu

- **Yemekte ya da kahve içerken:** günün dua konularıyla bir arkadaşınızla, bir iş arkadaşınızla veya ailenizle dua edin.
- **Küçük grubunuzla veya kilisenizle:** dua konularını paylaşın ve kampanyanızın dua ettiği insanlar için dua edin.
- **Çevrimiçi:** başkalarını birlikte dua etmek için kısa bir görüntülü görüşmeye davet edin; bir kez ya da Ramazan boyunca her hafta.

> "Nerede iki ya da üç kişi benim adımla toplanırsa, ben de orada, aralarındayım." (Matta 18:20)

[button: Dua sayfamı aç]({pray_url})`
    },
    'ramadan-i.beyond': {
      subject: 'Ramazan bitince dua bitmez',
      preheader: 'Dua etmeye ve duada büyümeye devam etmenin yolları.',
      body: `![Bir deftere yazı yazan bir el](image:journal.jpg)

Ramazan boyunca {site} ile dua ettiğiniz için teşekkür ederiz. Tanrı dualarınızın her birini duydu.

Uluslar için dua burada bitmek zorunda değil:

- **Dua zamanınızı koruyun.** Edindiğiniz alışkanlık bir armağandır. Her gün aynı saatte, aynı insanlar için dua etmeye devam edin.
- **Başka bir kampanyaya katılın.** Dua kampanyaları yıl boyunca halklar, yerler ve olaylar için düzenlenir.
- **Duada büyümeye devam edin.** Dua Döngüsü, Kutsal Kitap'ın bize öğrettiği 12 dua yolunda, her biri beş dakika olmak üzere size rehberlik eder. Kendiniz kullanın ve İsa'yı izlemesine yardım ettiğiniz biriyle de paylaşın.

> "Sürekli dua edin." (1 Selanikliler 5:17)

[button: Dua Döngüsü'nü dene](${PRAYER_CYCLE_URL})`
    },

    // ── General intercessor ──
    'general-i.why': {
      subject: 'Dualarınız önemli',
      preheader: 'Dua ettiğinizde neler olur ve dua zamanlarınız nasıl işler.',
      body: `![Ellerini kaldırarak tapınan insanlar](image:crowd-worship.jpg)

{campaign} ile dua etmek için kaydolduğunuz için teşekkür ederiz. Dua etmeye hazırlanmanıza yardımcı olacak birkaç kısa e-posta göndereceğiz.

Dua ettiğinizde Tanrı, dua ettiğiniz insanlarda ve yerlerde çalışır. Sizde de çalışır: başkaları için dua etmek onlara olan sevginizi büyütür ve sizi O'na yaklaştırır.

> "Her şeyden önce şunu öğütlerim: Tanrı yoluna tam bir bağlılık ve ağırbaşlılık içinde sakin ve huzurlu bir yaşam sürelim diye, krallarla bütün üst yöneticiler dahil, bütün insanlar için dilekler, dualar, yakarışlar ve şükürler sunulsun." (1 Timoteos 2:1–2)

## Dua zamanlarınız nasıl işler

- Her dua zamanınızdan önce, o zamanın dua konularına giden bir bağlantıyla bir hatırlatma alacaksınız.
- Dua zamanınızı Tanrı'nın huzurunda geçirin ve dualarınıza yön vermesi için dua konularını kullanın.
- Başkalarını da sizinle dua etmeye davet etmeyi düşünün.

Dua zamanlarınızı veya hatırlatmalarınızı değiştirmeniz mi gerekiyor?

[button: Dua zamanlarımı yönet]({manage_url})`
    },
    'general-i.expect': {
      subject: 'Dua zamanınızdan en iyi şekilde yararlanmak',
      preheader: 'Yardımcı olan birkaç şey ve Tanrı\'nın yaptıklarını neden yazmalısınız.',
      body: `![Alacakaranlıkta denize bakan bir dürbün](image:looking-ahead.jpg)

İster yıllardır dua ediyor olun ister bu sizin için yeni olsun, birkaç şey yardımcı olur.

## İyi bir dua zamanının anahtarları

- Her seferinde dönebileceğiniz sessiz bir yer bulun.
- Telefonunuzun bildirimlerini kapatın.
- Kutsal Kitap'ınızı yanınıza alın ve dua konularındaki ayetleri yavaşça okuyun.
- Acele etmeyin. Planladığınızdan uzun dua ederseniz, ne güzel!

**Tanrı'nın yaptıklarını yazın.** Dua ederken bir duanın yanıtlandığını görebilir, O'nun esenliğini hissedebilir, O'ndan bir söz ya da bir görüntü alabilir veya dua ettiğiniz insanlara karşı yeni bir sevgi duyabilirsiniz. Bunu yazın ve Tanrı'nın yaptıklarını başka biriyle paylaşmayı düşünün.

> "Ama siz dua edeceğiniz zaman iç odanıza çekilip kapıyı örtün ve gizlide olan Babanız'a dua edin. Gizlilik içinde yapılanı gören Babanız sizi ödüllendirecektir." (Matta 6:6)

[button: Dua sayfamı aç]({pray_url})`
    },
    'general-i.invite': {
      subject: 'Sizinle kim dua edebilir?',
      preheader: 'Katılan her kişi, Tanrı\'nın önüne yükselen dualara katkıda bulunur.',
      body: `![Gün batımında bir tepede yan yana duran arkadaşlar](image:friends-together.jpg)

{campaign} ile dua ettiğiniz için teşekkür ederiz. Sizinle dua etmesi için birini davet eder misiniz?

Vahiy kitabında, Tanrı halkının duaları O'nun tahtının önüne buhur gibi yükselir. Davet ettiğiniz her kişi bu sunuya katkıda bulunur.

> "Her birinin elinde birer lir ve kutsalların duaları olan buhur dolu altın taslar vardı." (Vahiy 5:8)

**Kimi davet edebileceğinizi Rab'be sorun.** Aklınıza birini getiriyor mu, bakın:

- arkadaşlar ve aile
- kiliseniz veya küçük grubunuz
- birlikte çalıştığınız ya da okuduğunuz kişiler

Aklınıza hiç isim gelmiyorsa, Zúme'nin [100 Kişilik Listesi](${LIST_OF_100_URL}), Tanrı'nın çevrenize yerleştirdiği insanları yazmanıza yardımcı olur.

Onlara neden kaydolduğunuzu anlatın ve kaydolmaları için bağlantıyı onlara da gönderin. Birini duaya davet etmek, öğrenci yetiştiren bir öğrenci olmanın parçasıdır.

[button: Birini duaya davet et]({share_url})`
    },
    'general-i.together': {
      subject: 'Birlikte dua etmek',
      preheader: 'Tek başınıza dua etmek için kaydoldunuz. Başkalarıyla da dua etmeniz için birkaç neden.',
      body: `![Bir masanın üzerinde yan yana duran farklı insanların elleri](image:hands-together.jpg)

Büyük olasılıkla tek başınıza dua etmek için kaydoldunuz. Başka biriyle de dua etmeyi düşündünüz mü?

Birlikte dua etmek, devam etmenize yardım eder ve başkalarına nasıl dua edileceğini gösterir. Öğrenciler böyle öğrenci yetiştirir: yalnızca dua ederek değil, başkalarının dua etmesine yardım ederek.

## Başlamanın üç yolu

- **Yemekte ya da kahve içerken:** dua konularıyla bir arkadaşınızla, bir iş arkadaşınızla veya ailenizle dua edin.
- **Küçük grubunuzla veya kilisenizle:** dua konularını paylaşın ve kampanyanızın dua ettiği insanlar için dua edin.
- **Çevrimiçi:** başkalarını birlikte dua etmek için kısa bir görüntülü görüşmeye davet edin; bir kez ya da her hafta.

> "Nerede iki ya da üç kişi benim adımla toplanırsa, ben de orada, aralarındayım." (Matta 18:20)

[button: Dua sayfamı aç]({pray_url})`
    },
    'general-i.deeper': {
      subject: 'Duada büyümek',
      preheader: 'Duada büyümeye devam etmenin bir yolu.',
      body: `![Bir deftere yazı yazan bir el](image:journal.jpg)

{campaign} ile dua ettiğiniz için teşekkür ederiz. Tanrı dualarınızın her birini duydu.

Duada büyümeye devam etmenin bir yolu: **Dua Döngüsü**, Kutsal Kitap'ın bize öğrettiği 12 dua yolunda, her biri beş dakika olmak üzere size rehberlik eder. Sonunda bir saat dua etmiş olursunuz. Kendiniz kullanın ve İsa'yı izlemesine yardım ettiğiniz biriyle de paylaşın.

> "İsa bir yerde dua ediyordu. Duasını bitirince öğrencilerinden biri, ‹‹Ya Rab›› dedi, ‹‹Yahya'nın kendi öğrencilerine öğrettiği gibi sen de bize dua etmesini öğret.››" (Luka 11:1)

[button: Dua Döngüsü'nü dene](${PRAYER_CYCLE_URL})`
    },

    // ── Ramadan champion ──
    'ramadan-c.welcome': {
      subject: 'Hoş geldiniz, dua kampanyası lideri',
      preheader: 'Bir Ramazan kampanyası başlattığınız için teşekkür ederiz. Kampanyanızı nasıl hazırlayacağınızı anlatıyoruz.',
      body: `![Ellerini kaldırarak tapınan bir adam](image:worship-hands.jpg)

::: goal people
{site} üzerinde bir Ramazan kampanyası başlattığınız için teşekkür ederiz! Ramazan boyunca Müslümanlar için dua etmek üzere insanları bir araya getiren, dünyanın dört bir yanındaki kampanya liderlerine katıldınız.
:::

::: goal prayer_time
{site} üzerinde bir Ramazan kampanyası başlattığınız için teşekkür ederiz! Ramazan boyunca her gün Müslümanlar için saatlerce dua edilmesini sağlayan, dünyanın dört bir yanındaki kampanya liderlerine katıldınız.
:::

::: goal coverage
{site} üzerinde bir Ramazan kampanyası başlattığınız için teşekkür ederiz! Ramazan boyunca Müslümanlar için 7/24 dua etmek üzere insanları bir araya getiren, dünyanın dört bir yanındaki kampanya liderlerine katıldınız.
:::

Bir kampanya lideri olarak insanları yalnızca duaya davet etmezsiniz: başkalarının dua etmeyi öğrenmesine yardım edersiniz. Bu, öğrenci yetiştirmektir ve Prayer.Tools'un merkezinde yer alır.

## Başlarken

1. **Tanıtım sayfanız.** Paylaştığınız sayfa budur. [Landing page]({landing_url}) bölümünde vizyonunuzu yazın ve bir fotoğraf ekleyin.
2. **Dua içeriğiniz.** Bunlar, kampanyanızda dua edenlerin her dua ettiklerinde görecekleri dua konularıdır. Prayer.Tools, Ramazan için 30 günlük dua konusu sağlar. Bu yılın içeriğini henüz göremiyorsanız, hâlâ hazırlanıyor demektir. Kendi içeriğinizi de [Content]({content_url}) bölümünde ekleyebilirsiniz.
3. **Ekibiniz.** Size yardım edecek kişileri [Team]({team_url}) bölümünde davet edin.
4. **Kendiniz de dua etmek için kaydolun:** [kampanya sayfanızdan]({campaign_url}). Kampanyanızda dua edenlerin aldığı e-postaların aynısını alırsınız; hepsini [Email series]({email_series_url}) altında da görebilirsiniz.

Kampanyanız başka dillerde de gösterilebilir: bu dilleri [Settings]({settings_url}) bölümünde, Languages and time zone altında açın.

> "Bu nedenle ürünün sahibi Rab'be yalvarın, ürününü kaldıracak işçiler göndersin." (Matta 9:38)

[button: Sitenizi aç]({site_admin_url})`
    },
    'ramadan-c.mobilize': {
      subject: 'İnsanları duaya davet etmek',
      preheader: 'Kendi çevreniz iyi bir başlangıç. Daha geniş bir kitleye nasıl ulaşacağınızı anlatıyoruz.',
      body: `![Ellerini kaldırarak tapınan insanlar](image:crowd-worship.jpg)

Tanıtım sayfanız hazır olduğunda, Tanrı'nın yüreğinize koyduğu Müslüman halk için insanları duaya davet etme zamanı gelir.

::: goal people
**Hedef sayınızı belirleyin.** Kampanyanız, dua etmek için kaç kişinin kaydolduğunu sayar. İnsanları davet ederken kaç kişiyi hedeflediğinizi söyleyin: net bir sayı, daha büyük bir şeyin parçası olduklarını görmelerine yardım eder.
:::

::: goal prayer_time
**Dua saatleriyle düşünün.** Kampanyanız, insanların her gün ne kadar dua etmeyi üstlendiğini toplar. Her dua zamanı önemlidir: her biri 15 dakika dua eden dört kişi, günde bir saat dua demektir.
:::

::: goal coverage
**Kaç kişiye ihtiyacınız var?** Günün 24 saatini kapsamak için günde 15 dakika dua eden 96 kişi gerekir. Bazı saatleri doldurmak zordur; özellikle dua edenlerin çoğu aynı yerde yaşıyorsa gecenin ortası. Bu yüzden yaklaşık 200 kişiyi hedefleyin. Başka saat dilimlerindeki ağları da arayın; örneğin dünyanın öbür ucundaki bir kilise.
:::

Kendi çevrenizi davet etmek harika bir başlangıçtır, ama bir kampanyayı doldurmaya genellikle yetmez. Pastörlerden, misyonerlerden ve arkadaşlarınızdan kendi çevrelerini de davet etmelerini isteyin.

## Listenizde kimler var?

::: goal people, prayer_time
- Daha önce sizinle dua etmiş kişiler
- Kiliseniz veya küçük grubunuz
- Misyon kuruluşları, hizmetler ve dua ağları
- Başka ülkelerdeki arkadaşlar ve ortaklar
:::

::: goal coverage
- Daha önce sizinle dua etmiş kişiler
- Kiliseniz veya küçük grubunuz
- Misyon kuruluşları, hizmetler ve dua ağları
- Başka ülkelerdeki arkadaşlar ve ortaklar; sizin bulunduğunuz yerde gece olduğunda onlar dua edebilir
:::

Hâlâ fikir mi arıyorsunuz? Zúme'nin [100 Kişilik Listesi](${LIST_OF_100_URL}), Tanrı'nın çevrenize yerleştirdiği herkesi yazmanıza yardımcı olur.

**Davet ederken bir hikâye anlatın.** Tanrı'nın daha önce bir duayı yanıtladığı bir an, insanların bunun neden önemli olduğunu görmesine yardım eder. Onları tanıtım sayfanıza yönlendirin, Ramazan boyunca günde 15 dakika dua etmek için kaydolmalarını ve başkalarını da davet etmelerini isteyin.

> "Birbirimizi sevgi ve iyi işler için nasıl gayrete getirebileceğimizi düşünelim." (İbraniler 10:24)

[button: Tanıtım sayfanızı aç]({landing_url})`
    },
    'ramadan-c.team': {
      subject: 'Tek başınıza yapmayın',
      preheader: 'Ramazan kampanyanızı yürütmenize yardım edebilecek dört kişi.',
      body: `![Bir masanın üzerinde yan yana duran farklı insanların elleri](image:hands-together.jpg)

Ramazan kampanyanızı tek başınıza yürütmek zorunda değilsiniz. Yardım edebilecek kişileri arayın:

- **Kilise koordinatörü:** kilisenizde insanları duaya kim toplayabilir?
- **İçerik üreticisi:** dua ettiğiniz insanlar hakkında kim fotoğraf veya video hazırlayabilir?
- **Teknik yardımcı:** takılan dua edenlere kim yardım edebilir?
- **Çeviri yardımcısı:** başka bir dildeki dua içeriğine kim yardım edebilir?

Onları [Team]({team_url}) bölümünde davet edin. Tanıtım sayfası, içerik ve e-posta konusunda yardım edebilecekler.

**Kampanyanızda dua edenler için her gün dua edin**; Tanrı bu kampanya aracılığıyla onların yüreklerinde çalışsın.

> "Bir yanda Harun, öbür yanda Hur Musa'nın ellerini yukarıda tuttular. Güneş batıncaya dek Musa'nın elleri yukarıda kaldı." (Mısır'dan Çıkış 17:12)

[button: Ekibinizi davet edin]({team_url})`
    },
    'ramadan-c.multiply': {
      subject: 'Başka kim bir Ramazan kampanyası yürütebilir?',
      preheader: 'Prayer.Tools\'u, yüreğinde bir Müslüman halk taşıyan biriyle paylaşın.',
      body: `![Gün batımında bir tepede yan yana duran arkadaşlar](image:friends-together.jpg)

Yüreğinde bir Müslüman halk ya da yer taşıyan birini tanıyor musunuz? O da kendi Ramazan dua kampanyasını yürütebilir.

Kendi kampanyanızı yürütmenin nasıl bir deneyim olduğunu anlatın ve Prayer.Tools'u bugün onunla paylaşın: [prayer.tools](https://prayer.tools)

> "Birçok tanık önünde benden işittiğin sözleri, başkalarına da öğretmeye yeterli olacak güvenilir kişilere emanet et." (2 Timoteos 2:2)`
    },
    'ramadan-c.gaps': {
      subject: 'Bir hafta kaldı',
      preheader: 'Hedefinize ne kadar yaklaştığınızı ve ona nasıl ulaşacağınızı görün.',
      body: `![Akşam güneşinde bir dünya küresi tutan eller](image:globe-in-hand.jpg)

Ramazan {starts_on} tarihinde başlıyor. Son haftayı en iyi şekilde nasıl değerlendirebileceğinizi anlatıyoruz.

::: goal people
**Ne kadar yaklaştığınızı görün.** [Stats]({stats_url}), şimdiye kadar kaç kişinin kaydolduğunu hedefinizle karşılaştırarak gösterir.

## Hedefinize ulaşın

- Kaydolan herkesten bir kişiyi daha davet etmesini isteyin.
- Bir küçük gruptan veya kiliseden birlikte kaydolmasını isteyin.
- Tanıtım sayfanızı bir kez daha paylaşın ve kaç kişiye daha ihtiyacınız olduğunu söyleyin.
:::

::: goal prayer_time
**Ne kadar yaklaştığınızı görün.** [Stats]({stats_url}), insanların her gün ne kadar dua etmeyi üstlendiğini hedefinizle karşılaştırarak gösterir.

## Hedefinize ulaşın

- Kaydolan herkesten bir kişiyi daha davet etmesini isteyin. Her yeni dua zamanı toplama eklenir.
- Bir küçük gruptan veya kiliseden günde bir saati birlikte üstlenmesini isteyin.
- Tanıtım sayfanızı bir kez daha paylaşın ve daha ne kadar duaya ihtiyaç olduğunu söyleyin.
:::

::: goal coverage
**Hangi saatlerin hâlâ boş olduğunu görün.** [Stats]({stats_url}), günün hangi saatlerinde dua eden biri olduğunu ve hangilerinin hâlâ boş olduğunu gösterir. Gecenin ortasını doldurmak genellikle en zorudur.

## Boşlukları doldurun

- Yurt dışındaki birinden gece saatlerinizi üstlenmesini isteyin. Onun bulunduğu yerde gündüzdür.
- Bir küçük gruptan veya kiliseden birkaç saatlik bir bloğu birlikte üstlenmesini isteyin.
- Tanıtım sayfanızı bir kez daha paylaşın ve hâlâ boş olan saatleri belirtin.
:::

**Dua edenleri hazırlayın.** Kaydolan herkese [Email]({email_url}) bölümünden kısa bir not gönderin: onlara teşekkür edin, kampanyanın ne zaman başladığını hatırlatın ve bir kişiyi daha davet etmelerini isteyin.

> "Ey Yeruşalim, surlarına bekçiler diktim, Gece gündüz hiç susmayacaklar." (Yeşaya 62:6)

[button: Stats sayfasını aç]({stats_url})`
    },
    'ramadan-c.keep-going': {
      subject: 'Ramazan\'dan sonra duayı sürdürmek',
      preheader: 'Ramazan bittiğinde dua edenlere neler gider ve sonrasında ne olur.',
      body: `![Alacakaranlıkta denize bakan bir dürbün](image:looking-ahead.jpg)

Ramazan'ın bitmesine bir hafta kaldı. Sizinle dua eden insanların Ramazan bittikten sonra nasıl dua etmeye devam edebileceğini şimdiden düşünün.

Bir kampanya sona erdiğinde dua eden herkes bir teşekkür e-postası alır: kaç kez dua ettikleri, sizin mesajınız ve tek bir düğme. Ardından kampanya sayfası, Tanrı'nın yaptıklarıyla ilgili hikâyelerini paylaşmalarını ister.

## Ramazan bitmeden önce

- **Teşekkür mesajınızı yazın.** [Campaigns]({campaigns_url}) bölümünde kampanyayı açın ve Thank-you message alanını doldurun.
- **Sırada ne olduğunu seçin.** Düğme onları bir sonraki kampanyanıza davet edebilir ya da kilisenize, bir gruba veya başka bir dua çalışmasına yönlendirebilir.
- **Gönderilen hikâyeleri paylaşmayı planlayın.**

Prayer.Tools, dua yoluyla öğrenci yetiştirmek için var. Dua, dua ettiğimiz insanları ve yerleri değiştirir; dua ederken bizi de değiştirir.

> "İyilik yapmaktan usanmayalım. Gevşemezsek mevsiminde biçeriz." (Galatyalılar 6:9)

[button: Teşekkür mesajınızı yazın]({campaigns_url})`
    },
    'ramadan-c.beyond': {
      subject: 'Bu Ramazan duaya önderlik ettiğiniz için teşekkür ederiz',
      preheader: 'Hikâyeniz ve sırada neler olabileceği.',
      body: `![Mekke'deki Mescid-i Haram](image:mecca.jpg)

Bu Ramazan {site} ile duaya önderlik ettiğiniz için teşekkür ederiz. O duaların neler yaptığını tümüyle yalnızca Tanrı bilir.

**Hikâyenizi duymak isteriz.** Bu e-postayı yanıtlayın ve nasıl geçtiğini bize anlatın.

## Sırada neler olabilir

- **Kurban Bayramı çevresinde kısa bir kampanya**, Ramazan'dan yaklaşık iki ay sonra.
- **Sürekli bir kampanya**: dua edenler dua zamanlarını sürdürür, siz de onlar için dua konuları yazarsınız.
- **Gelecek Ramazan başka birinin kampanyası.** Prayer.Tools'u kampanya yürütebilecek biriyle paylaşın: [prayer.tools](https://prayer.tools)

> "Görkemini uluslara, Harikalarını bütün halklara anlatın!" (Mezmur 96:3)

[button: Yeni bir kampanya başlat]({campaigns_url})`
    },

    // ── General champion ──
    'general-c.welcome': {
      subject: 'Hoş geldiniz, dua kampanyası lideri',
      preheader: '{campaign} adlı kampanyayı başlattığınız için teşekkür ederiz. Kampanyanızı nasıl hazırlayacağınızı anlatıyoruz.',
      body: `![Ellerini kaldırarak tapınan bir adam](image:worship-hands.jpg)

{campaign} adlı kampanyayı başlattığınız için teşekkür ederiz! Halklar, yerler ve olaylar için dua etmek üzere insanları bir araya getiren, dünyanın dört bir yanındaki kampanya liderlerine katıldınız.

Bir kampanya lideri olarak insanları yalnızca duaya davet etmezsiniz: başkalarının dua etmeyi öğrenmesine yardım edersiniz. Bu, öğrenci yetiştirmektir ve Prayer.Tools'un merkezinde yer alır.

## Başlarken

1. **Tanıtım sayfanız.** Paylaştığınız sayfa budur. [Landing page]({landing_url}) bölümünde vizyonunuzu yazın ve bir fotoğraf ekleyin.
2. **Dua içeriğiniz.** Bunlar, kampanyanızda dua edenlerin her dua ettiklerinde görecekleri dua konularıdır. Kendiniz yazın ya da [Content]({content_url}) bölümünde bir kütüphane kullanın.
3. **Ekibiniz.** Size yardım edecek kişileri [Team]({team_url}) bölümünde davet edin.
4. **Kendiniz de dua etmek için kaydolun:** [kampanya sayfanızdan]({campaign_url}). Kampanyanızda dua edenlerin aldığı e-postaların aynısını alırsınız; hepsini [Email series]({email_series_url}) altında da görebilirsiniz.

Kampanyanız başka dillerde de gösterilebilir: bu dilleri [Settings]({settings_url}) bölümünde, Languages and time zone altında açın.

> "Bu nedenle ürünün sahibi Rab'be yalvarın, ürününü kaldıracak işçiler göndersin." (Matta 9:38)

[button: Sitenizi aç]({site_admin_url})`
    },
    'general-c.mobilize': {
      subject: 'İnsanları duaya davet etmek',
      preheader: 'Kendi çevreniz iyi bir başlangıç. Daha geniş bir kitleye nasıl ulaşacağınızı anlatıyoruz.',
      body: `![Ellerini kaldırarak tapınan insanlar](image:crowd-worship.jpg)

Tanıtım sayfanız hazır olduğunda, insanları duaya davet etme zamanı gelir.

Kendi çevrenizi davet etmek harika bir başlangıçtır, ama bir kampanyayı doldurmaya genellikle yetmez. Pastörlerden, misyonerlerden ve arkadaşlarınızdan kendi çevrelerini de davet etmelerini isteyin.

## Listenizde kimler var?

::: goal people, prayer_time
- Daha önce sizinle dua etmiş kişiler
- Kiliseniz veya küçük grubunuz
- Misyon kuruluşları, hizmetler ve dua ağları
- Başka ülkelerdeki arkadaşlar ve ortaklar
:::

::: goal coverage
- Daha önce sizinle dua etmiş kişiler
- Kiliseniz veya küçük grubunuz
- Misyon kuruluşları, hizmetler ve dua ağları
- Başka ülkelerdeki arkadaşlar ve ortaklar; sizin bulunduğunuz yerde gece olduğunda onlar dua edebilir
:::

Hâlâ fikir mi arıyorsunuz? Zúme'nin [100 Kişilik Listesi](${LIST_OF_100_URL}), Tanrı'nın çevrenize yerleştirdiği herkesi yazmanıza yardımcı olur.

**Davet ederken bir hikâye anlatın.** Tanrı'nın daha önce bir duayı yanıtladığı bir an, insanların bunun neden önemli olduğunu görmesine yardım eder. Onları tanıtım sayfanıza yönlendirin, bir dua zamanı için kaydolmalarını ve başkalarını da davet etmelerini isteyin.

> "Birbirimizi sevgi ve iyi işler için nasıl gayrete getirebileceğimizi düşünelim." (İbraniler 10:24)

[button: Tanıtım sayfanızı aç]({landing_url})`
    },
    'general-c.team': {
      subject: 'Tek başınıza yapmayın',
      preheader: 'Kampanyanızı yürütmenize yardım edebilecek dört kişi.',
      body: `![Bir masanın üzerinde yan yana duran farklı insanların elleri](image:hands-together.jpg)

{campaign} ile ilgili her şeyi tek başınıza yürütmek zorunda değilsiniz. Yardım edebilecek kişileri arayın:

- **Kilise koordinatörü:** kilisenizde insanları duaya kim toplayabilir?
- **İçerik üreticisi:** dua ettiğiniz insanlar hakkında kim fotoğraf veya video hazırlayabilir?
- **Teknik yardımcı:** takılan dua edenlere kim yardım edebilir?
- **Çeviri yardımcısı:** başka bir dildeki dua içeriğine kim yardım edebilir?

Onları [Team]({team_url}) bölümünde davet edin. Tanıtım sayfası, içerik ve e-posta konusunda yardım edebilecekler.

**Kampanyanızda dua edenler için her gün dua edin**; Tanrı bu kampanya aracılığıyla onların yüreklerinde çalışsın.

> "Bir yanda Harun, öbür yanda Hur Musa'nın ellerini yukarıda tuttular. Güneş batıncaya dek Musa'nın elleri yukarıda kaldı." (Mısır'dan Çıkış 17:12)

[button: Ekibinizi davet edin]({team_url})`
    },
    'general-c.anticipate': {
      subject: 'Duayı sürdürmek',
      preheader: 'Kampanya bittiğinde dua edenlere neler gider ve sonrasında ne olur.',
      body: `![Alacakaranlıkta denize bakan bir dürbün](image:looking-ahead.jpg)

{campaign} ile dua eden insanların kampanya bittikten sonra nasıl dua etmeye devam edebileceğini şimdiden düşünün.

Bir kampanya sona erdiğinde dua eden herkes bir teşekkür e-postası alır: kaç kez dua ettikleri, sizin mesajınız ve tek bir düğme. Ardından kampanya sayfası, Tanrı'nın yaptıklarıyla ilgili hikâyelerini paylaşmalarını ister.

## Kampanya bitmeden önce

- **Teşekkür mesajınızı yazın.** [Campaigns]({campaigns_url}) bölümünde kampanyayı açın ve Thank-you message alanını doldurun.
- **Sırada ne olduğunu seçin.** Düğme onları bir sonraki kampanyanıza davet edebilir ya da kilisenize, bir gruba veya başka bir dua çalışmasına yönlendirebilir.
- **Gönderilen hikâyeleri paylaşmayı planlayın.**

Prayer.Tools, dua yoluyla öğrenci yetiştirmek için var. Dua, dua ettiğimiz insanları ve yerleri değiştirir; dua ederken bizi de değiştirir.

> "İyilik yapmaktan usanmayalım. Gevşemezsek mevsiminde biçeriz." (Galatyalılar 6:9)

[button: Teşekkür mesajınızı yazın]({campaigns_url})`
    },
    'general-c.multiply': {
      subject: 'Başka kim bir kampanya yürütebilir?',
      preheader: 'Prayer.Tools\'u, yüreğinde bir halk ya da yer taşıyan biriyle paylaşın.',
      body: `![Gün batımında bir tepede yan yana duran arkadaşlar](image:friends-together.jpg)

{campaign} ile duaya önderlik ettiğiniz için teşekkür ederiz. O duaların neler yaptığını tümüyle yalnızca Tanrı bilir.

Yüreğinde bir halk, yer ya da olay taşıyan birini tanıyor musunuz? O da bir dua kampanyası yürütebilir. {campaign} ile yaşadığınız liderlik deneyimini anlatın ve Prayer.Tools'u bugün onunla paylaşın: [prayer.tools](https://prayer.tools)

**Hikâyenizi duymak isteriz.** Bu e-postayı yanıtlayın ve nasıl geçtiğini bize anlatın.

> "Birçok tanık önünde benden işittiğin sözleri, başkalarına da öğretmeye yeterli olacak güvenilir kişilere emanet et." (2 Timoteos 2:2)`
    }
  }
}

export default tr
