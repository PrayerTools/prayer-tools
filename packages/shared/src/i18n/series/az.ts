import type { SeriesLanguage } from '../email-series'
import { LIST_OF_100_URL, PRAYER_CYCLE_URL } from './links'

const az: SeriesLanguage = {
  common: {
    greeting: 'Salam, {name}!',
    greeting_none: 'Salam!',
    champion_reason: 'Prayer.Tools-da dua kampaniyası başlatdığınız üçün bu e-poçtu alırsınız.',
    sign_off: '— {sender}'
  },
  emails: {
    // ── Ramadan intercessor ──
    'ramadan-i.why': {
      subject: 'Ramazan ayında niyə dua edirik',
      preheader: 'Bir çox müsəlmanın Allahı ilin hər vaxtından daha çox axtardığı ay.',
      body: `![Əllərini qaldırıb ibadət edən kişi](image:worship-hands.jpg)

Bu Ramazan {site} ilə dua etmək üçün qeydiyyatdan keçdiyiniz üçün təşəkkür edirik. Duaya hazırlaşmağınıza kömək etmək üçün sizə bir neçə qısa e-poçt göndərəcəyik.

## Ramazan ayında niyə müsəlmanlar üçün dua etməli?

Ramazan İslamın beş sütunundan biridir. Təxminən 30 gün ərzində müsəlmanlar sübhdən gün batana qədər oruc tuturlar. Bu, bir çoxlarının Allahı ilin qalan vaxtında axtarmadıqları qədər axtardığı vaxtdır. Buna görə də Allahdan Özünü və Öz həqiqətini onlara açmasını diləmək üçün gözəl vaxtdır.

> “Məni axtaracaqsınız, əgər bütün qəlbinizlə axtarsanız, tapacaqsınız.” (Yeremya 29:13)

Dua sizi də dəyişir: müsəlmanlar üçün dua etdikcə Allah sizin onlara olan məhəbbətinizi artırır və sizi Özünə yaxınlaşdırır.

## Dua vaxtlarınız necə keçir

- Hər dua vaxtından əvvəl həmin günün dua mövzularına linki olan xatırlatma alacaqsınız.
- Dua vaxtınızı Allahın hüzurunda keçirin, dua mövzuları isə dualarınıza istiqamət versin.
- Başqalarını da sizinlə dua etməyə dəvət etməyi düşünün.

Dua vaxtlarınızı və ya xatırlatmaları dəyişmək istəyirsiniz?

[button: Dua vaxtlarımı idarə edin]({manage_url})`
    },
    'ramadan-i.expect': {
      subject: 'Dua vaxtı gələndə nə gözləməli',
      preheader: 'Gündəlik dua mövzuları, sizə yol göstərən taymer və bir neçə məsləhət.',
      body: `![Alaqaranlıqda suya baxan durbin](image:looking-ahead.jpg)

İllərdir dua edirsinizsə də, bu sizin üçün yenidirsə də, Ramazanda dua vaxtlarınız belə keçəcək.

## Hər dua vaxtı

- **Xatırlatma** hər dua vaxtından əvvəl həmin günün dua mövzularına linklə birlikdə gəlir.
- **Hər günün öz dua mövzuları var**: onlar Müqəddəs Yazılara əsaslanır və dua etdiyiniz insanlara yönəlib.
- **Taymer** dua səhifəsində dua vaxtınızı geri sayır və vaxt bitəndə səs verir. Gündə on beş dəqiqə Ramazan boyu təxminən 7½ saat edir.

Hər dəfə qayıda biləcəyiniz sakit bir yer tapın, telefonunuzun səsini söndürün və Müqəddəs Kitabınızı götürün. Tələsməyin: 15 dəqiqədən çox dua etsəniz, əla!

**Allahın etdiklərini yazın.** Dua edərkən duanızın cavablandığını görə, Onun sülhünü hiss edə, Ondan bir söz və ya görüntü ala, yaxud dua etdiyiniz insanlara qarşı yeni bir məhəbbət tapa bilərsiniz. Bunu yazın və Allahın etdiklərini başqası ilə bölüşməyi düşünün.

> “Amma sən dua etdiyin zaman öz otağına gir və qapını örtüb gizlində olan Atana dua et. Gizlində olanı görən Atan səni mükafatlandıracaq.” (Matta 6:6)

[button: Dua səhifəmi açın]({pray_url})`
    },
    'ramadan-i.invite': {
      subject: 'Kim sizinlə dua edə bilər?',
      preheader: 'Qoşulan hər bir insan Allahın önünə yüksələn dualara öz payını əlavə edir.',
      body: `![Gün batarkən təpədə birlikdə dayanan dostlar](image:friends-together.jpg)

Bu Ramazan {site} ilə dua etdiyiniz üçün təşəkkür edirik. Kimisə sizinlə dua etməyə dəvət edərdinizmi?

Vəhy kitabında Allahın xalqının duaları buxur kimi Onun taxtının önünə yüksəlir. Dəvət etdiyiniz hər bir insan bu təqdimə öz payını əlavə edir.

> “Hər birinin əlində çəng var idi və buxurla dolu qızıl nimçələr tuturdular ki, bunlar müqəddəslərin dualarıdır.” (Vəhy 5:8)

**Kimi dəvət edə biləcəyinizi Rəbbdən soruşun.** Baxın, O, kimi yadınıza salır:

- dostlar və ailə
- kilsəniz və ya kiçik qrupunuz
- birlikdə işlədiyiniz və ya oxuduğunuz insanlar

Hələ də fikir axtarırsınız? Zúme saytındakı [100 nəfərlik siyahı](${LIST_OF_100_URL}) Allahın ətrafınıza qoyduğu insanları yazmağa kömək edir.

Onlara niyə qeydiyyatdan keçdiyinizi danışın və qeydiyyat linkini onlara da göndərin. Kimisə duaya dəvət etmək şagird yetişdirən şagird olmağın bir hissəsidir.

[button: Kimisə duaya dəvət edin]({share_url})`
    },
    'ramadan-i.ready': {
      subject: 'Ramazana iki gün qalıb',
      preheader: 'İlk dua vaxtınızdan əvvəl edə biləcəyiniz bir neçə şey.',
      body: `![Gündəliyə yazan əl](image:journal.jpg)

Ramazan {starts_on} tarixində başlayır. İlk dua vaxtınızdan əvvəl edə biləcəyiniz bir neçə şey:

- **Dua vaxtlarınızı yoxlayın** və onları təqviminizə əlavə edin.
- **Yerinizi seçin:** hər dəfə qayıda biləcəyiniz sakit bir yer.
- **Allahdan diləyin** ki, ürəyinizi və dua etdiyiniz insanların ürəklərini hazırlasın.

> “Özünüzü duaya həsr edin və duada şükür edərək oyaq durun.” (Kolosselilərə 4:2)

[button: Dua vaxtlarımı idarə edin]({manage_url})`
    },
    'ramadan-i.together': {
      subject: 'Birlikdə dua etmək',
      preheader: 'Tək dua etmək üçün qeydiyyatdan keçmisiniz. Başqaları ilə də dua etmək niyə dəyərlidir?',
      body: `![Müxtəlif insanların masanın üstündə bir yerdə duran əlləri](image:hands-together.jpg)

Yəqin ki, tək dua etmək üçün qeydiyyatdan keçmisiniz. Bu Ramazan başqası ilə də birlikdə dua etməyi düşünmüsünüzmü?

Birlikdə dua etmək davam etməyinizə kömək edir və başqalarına necə dua etməyi göstərir. Şagirdlər şagirdləri belə yetişdirir: təkcə dua etməklə deyil, başqalarına dua etməkdə kömək etməklə.

## Başlamağın üç yolu

- **Yemək və ya qəhvə arxasında:** günün dua mövzuları ilə dostunuz, iş yoldaşınız və ya ailənizlə birlikdə dua edin.
- **Kiçik qrupunuz və ya kilsənizlə:** dua mövzularını paylaşın və kampaniyanızın dua etdiyi insanlar üçün dua edin.
- **Onlayn:** başqalarını birlikdə dua etmək üçün qısa video zəngə dəvət edin: bir dəfə və ya Ramazan boyu hər həftə.

> “Çünki harada iki və ya üç nəfər Mənim adımla yığılarsa, Mən də orada, onların arasındayam.” (Matta 18:20)

[button: Dua səhifəmi açın]({pray_url})`
    },
    'ramadan-i.beyond': {
      subject: 'Ramazan bitəndə dua dayanmır',
      preheader: 'Dua etməyə və duada böyüməyə davam etməyin yolları.',
      body: `![Gündəliyə yazan əl](image:journal.jpg)

Ramazan boyu {site} ilə dua etdiyiniz üçün təşəkkür edirik. Allah hər bir duanızı eşitdi.

Millətlər üçün dua burada dayanmalı deyil:

- **Dua vaxtınızı saxlayın.** Qazandığınız vərdiş bir hədiyyədir. Hər gün eyni vaxtda və eyni insanlar üçün dua edin.
- **Başqa kampaniyaya qoşulun.** Dua kampaniyaları il boyu xalqlar, yerlər və hadisələr üçün keçirilir.
- **Duada böyüməyə davam edin.** Dua Dövrü Müqəddəs Kitabın bizə öyrətdiyi 12 dua yolu ilə, hər birinə beş dəqiqə ayırmaqla, sizə yol göstərir. Ondan özünüz istifadə edin və İsanın ardınca getməyə kömək etdiyiniz biri ilə də bölüşün.

> “Durmadan dua edin.” (1 Saloniklilərə 5:17)

[button: Dua Dövrünü sınayın](${PRAYER_CYCLE_URL})`
    },

    // ── General intercessor ──
    'general-i.why': {
      subject: 'Dualarınız önəmlidir',
      preheader: 'Dua edəndə nə baş verir və dua vaxtlarınız necə keçir.',
      body: `![Əllərini qaldırıb ibadət edən insanlar](image:crowd-worship.jpg)

{campaign} kampaniyası ilə dua etmək üçün qeydiyyatdan keçdiyiniz üçün təşəkkür edirik. Duaya hazırlaşmağınıza kömək etmək üçün sizə bir neçə qısa e-poçt göndərəcəyik.

Dua edəndə Allah dua etdiyiniz insanlarda və yerlərdə iş görür. O, sizdə də iş görür: başqaları üçün dua etmək sizin onlara olan məhəbbətinizi artırır və sizi Ona yaxınlaşdırır.

> “Hər şeydən əvvəl xahiş edirəm: möminlik və ləyaqətlə sakit və rahat ömür sürməyimiz üçün, bütün insanlar, o cümlədən, padşahlar və hakimiyyət sahibi olanların hamısı üçün yalvarış, dua, vəsatət və şükürlər edilsin.” (1 Timoteyə 2:1–2)

## Dua vaxtlarınız necə keçir

- Hər dua vaxtından əvvəl həmin vaxtın dua mövzularına linki olan xatırlatma alacaqsınız.
- Dua vaxtınızı Allahın hüzurunda keçirin, dua mövzuları isə dualarınıza istiqamət versin.
- Başqalarını da sizinlə dua etməyə dəvət etməyi düşünün.

Dua vaxtlarınızı və ya xatırlatmaları dəyişmək istəyirsiniz?

[button: Dua vaxtlarımı idarə edin]({manage_url})`
    },
    'general-i.expect': {
      subject: 'Dua vaxtınızdan ən yaxşı şəkildə istifadə edin',
      preheader: 'Kömək edən bir neçə şey və Allahın etdiklərini niyə yazmalı.',
      body: `![Alaqaranlıqda suya baxan durbin](image:looking-ahead.jpg)

İllərdir dua edirsinizsə də, bu sizin üçün yenidirsə də, bir neçə şey kömək edir.

## Yaxşı dua vaxtının açarları

- Hər dəfə qayıda biləcəyiniz sakit bir yer tapın.
- Telefonunuzun bildirişlərini söndürün.
- Müqəddəs Kitabınızı götürün və dua mövzularındakı ayələri yavaş-yavaş oxuyun.
- Tələsməyin. Planlaşdırdığınızdan çox dua etsəniz, əla!

**Allahın etdiklərini yazın.** Dua edərkən duanızın cavablandığını görə, Onun sülhünü hiss edə, Ondan bir söz və ya görüntü ala, yaxud dua etdiyiniz insanlara qarşı yeni bir məhəbbət tapa bilərsiniz. Bunu yazın və Allahın etdiklərini başqası ilə bölüşməyi düşünün.

> “Amma sən dua etdiyin zaman öz otağına gir və qapını örtüb gizlində olan Atana dua et. Gizlində olanı görən Atan səni mükafatlandıracaq.” (Matta 6:6)

[button: Dua səhifəmi açın]({pray_url})`
    },
    'general-i.invite': {
      subject: 'Kim sizinlə dua edə bilər?',
      preheader: 'Qoşulan hər bir insan Allahın önünə yüksələn dualara öz payını əlavə edir.',
      body: `![Gün batarkən təpədə birlikdə dayanan dostlar](image:friends-together.jpg)

{campaign} kampaniyası ilə dua etdiyiniz üçün təşəkkür edirik. Kimisə sizinlə dua etməyə dəvət edərdinizmi?

Vəhy kitabında Allahın xalqının duaları buxur kimi Onun taxtının önünə yüksəlir. Dəvət etdiyiniz hər bir insan bu təqdimə öz payını əlavə edir.

> “Hər birinin əlində çəng var idi və buxurla dolu qızıl nimçələr tuturdular ki, bunlar müqəddəslərin dualarıdır.” (Vəhy 5:8)

**Kimi dəvət edə biləcəyinizi Rəbbdən soruşun.** Baxın, O, kimi yadınıza salır:

- dostlar və ailə
- kilsəniz və ya kiçik qrupunuz
- birlikdə işlədiyiniz və ya oxuduğunuz insanlar

Heç kimin adı ağlınıza gəlmirsə, Zúme saytındakı [100 nəfərlik siyahı](${LIST_OF_100_URL}) Allahın ətrafınıza qoyduğu insanları yazmağa kömək edir.

Onlara niyə qeydiyyatdan keçdiyinizi danışın və qeydiyyat linkini onlara da göndərin. Kimisə duaya dəvət etmək şagird yetişdirən şagird olmağın bir hissəsidir.

[button: Kimisə duaya dəvət edin]({share_url})`
    },
    'general-i.together': {
      subject: 'Birlikdə dua etmək',
      preheader: 'Tək dua etmək üçün qeydiyyatdan keçmisiniz. Başqaları ilə də dua etmək niyə dəyərlidir?',
      body: `![Müxtəlif insanların masanın üstündə bir yerdə duran əlləri](image:hands-together.jpg)

Yəqin ki, tək dua etmək üçün qeydiyyatdan keçmisiniz. Başqası ilə də birlikdə dua etməyi düşünmüsünüzmü?

Birlikdə dua etmək davam etməyinizə kömək edir və başqalarına necə dua etməyi göstərir. Şagirdlər şagirdləri belə yetişdirir: təkcə dua etməklə deyil, başqalarına dua etməkdə kömək etməklə.

## Başlamağın üç yolu

- **Yemək və ya qəhvə arxasında:** dua mövzuları ilə dostunuz, iş yoldaşınız və ya ailənizlə birlikdə dua edin.
- **Kiçik qrupunuz və ya kilsənizlə:** dua mövzularını paylaşın və kampaniyanızın dua etdiyi insanlar üçün dua edin.
- **Onlayn:** başqalarını birlikdə dua etmək üçün qısa video zəngə dəvət edin: bir dəfə və ya hər həftə.

> “Çünki harada iki və ya üç nəfər Mənim adımla yığılarsa, Mən də orada, onların arasındayam.” (Matta 18:20)

[button: Dua səhifəmi açın]({pray_url})`
    },
    'general-i.deeper': {
      subject: 'Duada böyümək',
      preheader: 'Duada böyüməyə davam etməyin bir yolu.',
      body: `![Gündəliyə yazan əl](image:journal.jpg)

{campaign} kampaniyası ilə dua etdiyiniz üçün təşəkkür edirik. Allah hər bir duanızı eşitdi.

Duada böyüməyə davam etməyin bir yolu: **Dua Dövrü** Müqəddəs Kitabın bizə öyrətdiyi 12 dua yolu ilə, hər birinə beş dəqiqə ayırmaqla, sizə yol göstərir. Sonunda bir saat dua etmiş olacaqsınız. Ondan özünüz istifadə edin və İsanın ardınca getməyə kömək etdiyiniz biri ilə də bölüşün.

> “Ya Rəbb, Yəhya öz şagirdlərinə öyrətdiyi kimi Sən də bizə dua etməyi öyrət.” (Luka 11:1)

[button: Dua Dövrünü sınayın](${PRAYER_CYCLE_URL})`
    },

    // ── Ramadan champion ──
    'ramadan-c.welcome': {
      subject: 'Xoş gəlmisiniz, dua kampaniyası rəhbəri',
      preheader: 'Ramazan kampaniyası başlatdığınız üçün təşəkkür edirik. Onu belə hazırlaya bilərsiniz.',
      body: `![Əllərini qaldırıb ibadət edən kişi](image:worship-hands.jpg)

::: goal people
{site} saytında Ramazan kampaniyası başlatdığınız üçün təşəkkür edirik! Siz Ramazan ayında insanları müsəlmanlar üçün dua etməyə toplayan, dünyanın hər yerindəki kampaniya rəhbərlərinə qoşuldunuz.
:::

::: goal prayer_time
{site} saytında Ramazan kampaniyası başlatdığınız üçün təşəkkür edirik! Siz Ramazan ayında müsəlmanlar üçün hər gün saatlarla dua toplayan, dünyanın hər yerindəki kampaniya rəhbərlərinə qoşuldunuz.
:::

::: goal coverage
{site} saytında Ramazan kampaniyası başlatdığınız üçün təşəkkür edirik! Siz Ramazan ayında insanları müsəlmanlar üçün gecə-gündüz dua etməyə toplayan, dünyanın hər yerindəki kampaniya rəhbərlərinə qoşuldunuz.
:::

Kampaniya rəhbəri kimi siz insanları sadəcə duaya dəvət etmirsiniz: başqalarına dua etməyi öyrənməkdə kömək edirsiniz. Bu, şagird yetişdirməkdir və Prayer.Tools-un mərkəzində dayanır.

## Başlamaq üçün

1. **Ana səhifəniz.** Bu, paylaşdığınız səhifədir. Vizyonunuzu və bir foto [Landing page]({landing_url}) bölməsində əlavə edin.
2. **Dua mövzularınız.** Bunlar dua edənlərin hər dəfə dua edərkən görəcəyi mövzulardır. Prayer.Tools Ramazan üçün 30 günlük dua mövzuları təqdim edir. Bu ilin mövzularını hələ görmürsünüzsə, onlar hələ hazırlanır. Öz mövzularınızı da [Content]({content_url}) bölməsində əlavə edə bilərsiniz.
3. **Komandanız.** Sizə kömək edəcək insanları [Team]({team_url}) bölməsində dəvət edin.
4. **Özünüz də dua etmək üçün qeydiyyatdan keçin**: bunu [kampaniyanızın səhifəsində]({campaign_url}) edə bilərsiniz. Dua edənlərin aldığı e-poçtların eynisini alacaqsınız, hamısını isə [Email series]({email_series_url}) bölməsində görə bilərsiniz.

Kampaniyanız başqa dillərdə də göstərilə bilər: onları [Settings]({settings_url}) bölməsində, Languages and time zone altında aktivləşdirin.

> “Buna görə də məhsulun Sahibinə yalvarın ki, Öz məhsulunu yığmaq üçün işçilər göndərsin.” (Matta 9:38)

[button: Saytınızı açın]({site_admin_url})`
    },
    'ramadan-c.mobilize': {
      subject: 'İnsanları duaya dəvət etmək',
      preheader: 'Öz tanışlarınız bir başlanğıcdır. Daha çox insana belə çata bilərsiniz.',
      body: `![Əllərini qaldırıb ibadət edən insanlar](image:crowd-worship.jpg)

Ana səhifəniz hazır olduqdan sonra insanları Allahın ürəyinizə qoyduğu müsəlman xalqı üçün duaya dəvət etmək vaxtıdır.

::: goal people
**Rəqəminizi deyin.** Kampaniyanız dua etmək üçün neçə nəfərin qeydiyyatdan keçdiyini sayır. İnsanları dəvət edərkən neçə nəfəri hədəflədiyinizi deyin: aydın bir rəqəm onlara daha böyük bir işin parçası olduqlarını görməyə kömək edir.
:::

::: goal prayer_time
**Dua saatları ilə düşünün.** Kampaniyanız insanların hər gün nə qədər dua etməyi öhdəsinə götürdüyünü toplayır. Hər dua vaxtı önəmlidir: hər biri 15 dəqiqə dua edən dörd nəfər gündə bir saat dua deməkdir.
:::

::: goal coverage
**Neçə nəfər lazımdır?** Bütün 24 saatı əhatə etmək üçün gündə 15 dəqiqə dua edən 96 nəfər lazımdır. Bəzi saatları doldurmaq çətindir, xüsusilə dua edənlərinizin çoxu bir yerdə yaşayırsa, gecə yarısını. Ona görə də təxminən 200 nəfəri hədəfləyin. Başqa saat qurşaqlarındakı şəbəkələri də axtarın, məsələn, dünyanın o biri tərəfindəki bir kilsəni.
:::

Öz tanışlarınızı dəvət etmək gözəl başlanğıcdır, amma onlar adətən kampaniyanı doldurmağa kifayət etmir. Pastorlardan, missionerlərdən və dostlardan öz şəbəkələrini də dəvət etmələrini xahiş edin.

## Siyahınızda kimlər var?

::: goal people, prayer_time
- Əvvəllər sizinlə dua etmiş insanlar
- Kilsəniz və ya kiçik qrupunuz
- Missiya təşkilatları, xidmətlər və dua şəbəkələri
- Başqa ölkələrdəki dostlar və tərəfdaşlar
:::

::: goal coverage
- Əvvəllər sizinlə dua etmiş insanlar
- Kilsəniz və ya kiçik qrupunuz
- Missiya təşkilatları, xidmətlər və dua şəbəkələri
- Başqa ölkələrdəki dostlar və tərəfdaşlar: sizdə gecə olanda onlar dua edə bilər
:::

Hələ də fikir axtarırsınız? Zúme saytındakı [100 nəfərlik siyahı](${LIST_OF_100_URL}) Allahın ətrafınıza qoyduğu hər kəsi yazmağa kömək edir.

**Dəvət edərkən bir hekayə danışın.** Allahın əvvəllər duaya cavab verdiyi bir hadisə insanlara bunun niyə önəmli olduğunu görməyə kömək edir. Onları ana səhifənizə yönləndirin, Ramazan ayında gündə 15 dəqiqə dua etmək üçün qeydiyyatdan keçmələrini və başqalarını da dəvət etmələrini xahiş edin.

> “Bir-birimizi məhəbbətə və xeyirxah əməllər etmək üçün necə həvəsləndirmək haqqında fikirləşək.” (İbranilərə 10:24)

[button: Ana səhifənizi açın]({landing_url})`
    },
    'ramadan-c.team': {
      subject: 'Bunu tək etməyin',
      preheader: 'Ramazan kampaniyanıza rəhbərlik etməkdə sizə kömək edə biləcək dörd nəfər.',
      body: `![Müxtəlif insanların masanın üstündə bir yerdə duran əlləri](image:hands-together.jpg)

Ramazan kampaniyanıza tək rəhbərlik etməli deyilsiniz. Kömək edə biləcək insanları axtarın:

- **Kilsədə səfərbər edən:** kilsənizdə kim insanları duaya toplaya bilər?
- **Məzmun hazırlayan:** kim dua etdiyiniz insanlar haqqında foto və ya video hazırlaya bilər?
- **Texniki köməkçi:** kim çətinlik çəkən dua edənlərə kömək edə bilər?
- **Tərcümə köməkçisi:** kim başqa dildə dua mövzuları ilə kömək edə bilər?

Onları [Team]({team_url}) bölməsində dəvət edin. Onlar ana səhifə, məzmun və e-poçtla bağlı kömək edə biləcəklər.

**Hər gün dua edənləriniz üçün dua edin** ki, Allah bu kampaniya vasitəsilə onların ürəklərində iş görsün.

> “Əlinin birindən Harun, o birisindən isə Xur yapışdı. Beləcə Musanın gün batanacan əlləri möhkəm qaldı.” (Çıxış 17:12)

[button: Komandanızı dəvət edin]({team_url})`
    },
    'ramadan-c.multiply': {
      subject: 'Başqa kim Ramazan kampaniyasına rəhbərlik edə bilər?',
      preheader: 'Prayer.Tools-u ürəyində bir müsəlman xalqını daşıyan biri ilə bölüşün.',
      body: `![Gün batarkən təpədə birlikdə dayanan dostlar](image:friends-together.jpg)

Ürəyində bir müsəlman xalqı və ya yeri olan birini tanıyırsınızmı? O da öz Ramazan dua kampaniyasına rəhbərlik edə bilər.

Ona öz kampaniyanıza rəhbərlik etməyin necə olduğunu danışın və elə bu gün Prayer.Tools-u onunla bölüşün: [prayer.tools](https://prayer.tools)

> “Bir çox şahidlərin önündə məndən eşitdiyin sözləri başqalarına da öyrətməyə qadir olan sadiq adamlara həvalə et.” (2 Timoteyə 2:2)`
    },
    'ramadan-c.gaps': {
      subject: 'Bir həftə qalıb',
      preheader: 'Hədəfinizə nə qədər yaxın olduğunuzu və ona necə çatacağınızı görün.',
      body: `![Axşam günəşində qlobus tutan əllər](image:globe-in-hand.jpg)

Ramazan {starts_on} tarixində başlayır. Son həftədən ən yaxşı şəkildə belə istifadə edə bilərsiniz.

::: goal people
**Nə qədər yaxın olduğunuzu görün.** [Stats]({stats_url}) indiyədək neçə nəfərin qeydiyyatdan keçdiyini hədəfinizlə müqayisədə göstərir.

## Hədəfinizə çatın

- Qeydiyyatdan keçən hər kəsdən daha bir nəfəri dəvət etməsini xahiş edin.
- Bir kiçik qrupdan və ya kilsədən birlikdə qeydiyyatdan keçməsini xahiş edin.
- Ana səhifənizi bir dəfə də paylaşın və daha neçə nəfərin lazım olduğunu deyin.
:::

::: goal prayer_time
**Nə qədər yaxın olduğunuzu görün.** [Stats]({stats_url}) insanların hər gün nə qədər dua etməyi öhdəsinə götürdüyünü hədəfinizlə müqayisədə göstərir.

## Hədəfinizə çatın

- Qeydiyyatdan keçən hər kəsdən daha bir nəfəri dəvət etməsini xahiş edin. Hər yeni dua vaxtı ümumi cəmə əlavə olunur.
- Bir kiçik qrupdan və ya kilsədən birlikdə gündə bir saatı öz üzərinə götürməsini xahiş edin.
- Ana səhifənizi bir dəfə də paylaşın və hələ nə qədər dua lazım olduğunu deyin.
:::

::: goal coverage
**Hansı saatların hələ boş olduğunu görün.** [Stats]({stats_url}) günün hansı saatlarında kiminsə dua etdiyini, hansılarının isə hələ boş qaldığını göstərir. Adətən gecə yarısını doldurmaq ən çətindir.

## Boşluqları doldurun

- Xaricdə olan birindən gecə saatlarınızı əhatə etməsini xahiş edin. Onlarda o vaxt gündüzdür.
- Bir kiçik qrupdan və ya kilsədən birlikdə bir saat blokunu öz üzərinə götürməsini xahiş edin.
- Ana səhifənizi bir dəfə də paylaşın və hələ boş olan saatları deyin.
:::

**Dua edənlərinizi hazırlayın.** Qeydiyyatdan keçən hər kəsə [Email]({email_url}) bölməsindən qısa bir məktub göndərin: onlara təşəkkür edin, nə vaxt başladığını xatırladın və daha bir nəfəri dəvət etmələrini xahiş edin.

> “Ey Yerusəlim, divarlarının üstünə Mən qarovulçular qoydum. Gecə-gündüz onlar susmayacaq.” (Yeşaya 62:6)

[button: Stats bölməsini açın]({stats_url})`
    },
    'ramadan-c.keep-going': {
      subject: 'Ramazandan sonra duanı davam etdirmək',
      preheader: 'Ramazan bitəndə dua edənləriniz nə alır və sonra nə gəlir.',
      body: `![Alaqaranlıqda suya baxan durbin](image:looking-ahead.jpg)

Ramazanın bitməsinə bir həftə qalıb. Sizinlə dua edən insanların Ramazan bitdikdən sonra necə dua etməyə davam edə biləcəyini əvvəlcədən düşünün.

Kampaniya bitəndə dua edən hər kəs təşəkkür e-poçtu alır: neçə dəfə dua etdikləri, sizin mesajınız və bir düymə. Sonra kampaniyanın səhifəsi onlardan Allahın etdikləri barədə şahidliklərini bölüşmələrini xahiş edir.

## Ramazan bitməzdən əvvəl

- **Təşəkkür mesajınızı yazın.** [Campaigns]({campaigns_url}) bölməsində kampaniyanı açın və onun Thank-you message xanasını doldurun.
- **Sonra nə olacağını seçin.** Düymə onları növbəti kampaniyanıza dəvət edə, yaxud kilsənizə, bir qrupa və ya başqa bir dua işinə yönləndirə bilər.
- **İnsanların göndərdiyi şahidlikləri bölüşməyi planlaşdırın.**

Prayer.Tools dua vasitəsilə şagird yetişdirmək üçün var. Dua, dua etdiyimiz insanları və yerləri dəyişir, dua etdikcə bizi də dəyişir.

> “Yaxşılıq edərkən ruhdan düşməyək. Çünki əgər həvəsdən düşməsək, vaxtında biçərik.” (Qalatiyalılara 6:9)

[button: Təşəkkür mesajınızı yazın]({campaigns_url})`
    },
    'ramadan-c.beyond': {
      subject: 'Bu Ramazan duaya rəhbərlik etdiyiniz üçün təşəkkür edirik',
      preheader: 'Sizin hekayəniz və sonra nə ola bilər.',
      body: `![Məkkədəki Məscidül-Haram](image:mecca.jpg)

Bu Ramazan {site} ilə duaya rəhbərlik etdiyiniz üçün təşəkkür edirik. O duaların etdiyi hər şeyi yalnız Allah bilir.

**Hekayənizi eşitmək istərdik.** Bu e-poçta cavab yazın və necə keçdiyini bizə danışın.

## Sonra nə ola bilər

- **Qurban bayramı ətrafında qısa kampaniya**, Ramazandan təxminən iki ay sonra.
- **Davamlı kampaniya**: dua edənləriniz dua vaxtlarını saxlayır, siz isə onlar üçün dua mövzuları yazırsınız.
- **Növbəti Ramazan başqasının kampaniyası.** Prayer.Tools-u kampaniyaya rəhbərlik edə biləcək biri ilə bölüşün: [prayer.tools](https://prayer.tools)

> “Ehtişamını millətlərə elan edin, Xariqələrini bütün xalqlara bəyan edin!” (Zəbur 96:3)

[button: Yeni kampaniya başladın]({campaigns_url})`
    },

    // ── General champion ──
    'general-c.welcome': {
      subject: 'Xoş gəlmisiniz, dua kampaniyası rəhbəri',
      preheader: '{campaign} kampaniyasını başlatdığınız üçün təşəkkür edirik. Onu belə hazırlaya bilərsiniz.',
      body: `![Əllərini qaldırıb ibadət edən kişi](image:worship-hands.jpg)

{campaign} kampaniyasını başlatdığınız üçün təşəkkür edirik! Siz insanları xalqlar, yerlər və hadisələr üçün dua etməyə toplayan, dünyanın hər yerindəki kampaniya rəhbərlərinə qoşuldunuz.

Kampaniya rəhbəri kimi siz insanları sadəcə duaya dəvət etmirsiniz: başqalarına dua etməyi öyrənməkdə kömək edirsiniz. Bu, şagird yetişdirməkdir və Prayer.Tools-un mərkəzində dayanır.

## Başlamaq üçün

1. **Ana səhifəniz.** Bu, paylaşdığınız səhifədir. Vizyonunuzu və bir foto [Landing page]({landing_url}) bölməsində əlavə edin.
2. **Dua mövzularınız.** Bunlar dua edənlərin hər dəfə dua edərkən görəcəyi mövzulardır. Öz mövzularınızı yazın və ya [Content]({content_url}) bölməsində kitabxanadan istifadə edin.
3. **Komandanız.** Sizə kömək edəcək insanları [Team]({team_url}) bölməsində dəvət edin.
4. **Özünüz də dua etmək üçün qeydiyyatdan keçin**: bunu [kampaniyanızın səhifəsində]({campaign_url}) edə bilərsiniz. Dua edənlərin aldığı e-poçtların eynisini alacaqsınız, hamısını isə [Email series]({email_series_url}) bölməsində görə bilərsiniz.

Kampaniyanız başqa dillərdə də göstərilə bilər: onları [Settings]({settings_url}) bölməsində, Languages and time zone altında aktivləşdirin.

> “Buna görə də məhsulun Sahibinə yalvarın ki, Öz məhsulunu yığmaq üçün işçilər göndərsin.” (Matta 9:38)

[button: Saytınızı açın]({site_admin_url})`
    },
    'general-c.mobilize': {
      subject: 'İnsanları duaya dəvət etmək',
      preheader: 'Öz tanışlarınız bir başlanğıcdır. Daha çox insana belə çata bilərsiniz.',
      body: `![Əllərini qaldırıb ibadət edən insanlar](image:crowd-worship.jpg)

Ana səhifəniz hazır olduqdan sonra insanları duaya dəvət etmək vaxtıdır.

Öz tanışlarınızı dəvət etmək gözəl başlanğıcdır, amma onlar adətən kampaniyanı doldurmağa kifayət etmir. Pastorlardan, missionerlərdən və dostlardan öz şəbəkələrini də dəvət etmələrini xahiş edin.

## Siyahınızda kimlər var?

::: goal people, prayer_time
- Əvvəllər sizinlə dua etmiş insanlar
- Kilsəniz və ya kiçik qrupunuz
- Missiya təşkilatları, xidmətlər və dua şəbəkələri
- Başqa ölkələrdəki dostlar və tərəfdaşlar
:::

::: goal coverage
- Əvvəllər sizinlə dua etmiş insanlar
- Kilsəniz və ya kiçik qrupunuz
- Missiya təşkilatları, xidmətlər və dua şəbəkələri
- Başqa ölkələrdəki dostlar və tərəfdaşlar: sizdə gecə olanda onlar dua edə bilər
:::

Hələ də fikir axtarırsınız? Zúme saytındakı [100 nəfərlik siyahı](${LIST_OF_100_URL}) Allahın ətrafınıza qoyduğu hər kəsi yazmağa kömək edir.

**Dəvət edərkən bir hekayə danışın.** Allahın əvvəllər duaya cavab verdiyi bir hadisə insanlara bunun niyə önəmli olduğunu görməyə kömək edir. Onları ana səhifənizə yönləndirin, dua vaxtı seçib qeydiyyatdan keçmələrini və başqalarını da dəvət etmələrini xahiş edin.

> “Bir-birimizi məhəbbətə və xeyirxah əməllər etmək üçün necə həvəsləndirmək haqqında fikirləşək.” (İbranilərə 10:24)

[button: Ana səhifənizi açın]({landing_url})`
    },
    'general-c.team': {
      subject: 'Bunu tək etməyin',
      preheader: 'Kampaniyanıza rəhbərlik etməkdə sizə kömək edə biləcək dörd nəfər.',
      body: `![Müxtəlif insanların masanın üstündə bir yerdə duran əlləri](image:hands-together.jpg)

{campaign} kampaniyasına tək rəhbərlik etməli deyilsiniz. Kömək edə biləcək insanları axtarın:

- **Kilsədə səfərbər edən:** kilsənizdə kim insanları duaya toplaya bilər?
- **Məzmun hazırlayan:** kim dua etdiyiniz insanlar haqqında foto və ya video hazırlaya bilər?
- **Texniki köməkçi:** kim çətinlik çəkən dua edənlərə kömək edə bilər?
- **Tərcümə köməkçisi:** kim başqa dildə dua mövzuları ilə kömək edə bilər?

Onları [Team]({team_url}) bölməsində dəvət edin. Onlar ana səhifə, məzmun və e-poçtla bağlı kömək edə biləcəklər.

**Hər gün dua edənləriniz üçün dua edin** ki, Allah bu kampaniya vasitəsilə onların ürəklərində iş görsün.

> “Əlinin birindən Harun, o birisindən isə Xur yapışdı. Beləcə Musanın gün batanacan əlləri möhkəm qaldı.” (Çıxış 17:12)

[button: Komandanızı dəvət edin]({team_url})`
    },
    'general-c.anticipate': {
      subject: 'Duanı davam etdirmək',
      preheader: 'Kampaniya bitəndə dua edənləriniz nə alır və sonra nə gəlir.',
      body: `![Alaqaranlıqda suya baxan durbin](image:looking-ahead.jpg)

{campaign} kampaniyası ilə dua edən insanların kampaniya bitdikdən sonra necə dua etməyə davam edə biləcəyini əvvəlcədən düşünün.

Kampaniya bitəndə dua edən hər kəs təşəkkür e-poçtu alır: neçə dəfə dua etdikləri, sizin mesajınız və bir düymə. Sonra kampaniyanın səhifəsi onlardan Allahın etdikləri barədə şahidliklərini bölüşmələrini xahiş edir.

## Kampaniya bitməzdən əvvəl

- **Təşəkkür mesajınızı yazın.** [Campaigns]({campaigns_url}) bölməsində kampaniyanı açın və onun Thank-you message xanasını doldurun.
- **Sonra nə olacağını seçin.** Düymə onları növbəti kampaniyanıza dəvət edə, yaxud kilsənizə, bir qrupa və ya başqa bir dua işinə yönləndirə bilər.
- **İnsanların göndərdiyi şahidlikləri bölüşməyi planlaşdırın.**

Prayer.Tools dua vasitəsilə şagird yetişdirmək üçün var. Dua, dua etdiyimiz insanları və yerləri dəyişir, dua etdikcə bizi də dəyişir.

> “Yaxşılıq edərkən ruhdan düşməyək. Çünki əgər həvəsdən düşməsək, vaxtında biçərik.” (Qalatiyalılara 6:9)

[button: Təşəkkür mesajınızı yazın]({campaigns_url})`
    },
    'general-c.multiply': {
      subject: 'Başqa kim kampaniyaya rəhbərlik edə bilər?',
      preheader: 'Prayer.Tools-u ürəyində bir xalqı və ya yeri daşıyan biri ilə bölüşün.',
      body: `![Gün batarkən təpədə birlikdə dayanan dostlar](image:friends-together.jpg)

{campaign} kampaniyası ilə duaya rəhbərlik etdiyiniz üçün təşəkkür edirik. O duaların etdiyi hər şeyi yalnız Allah bilir.

Ürəyində bir xalq, yer və ya hadisə olan birini tanıyırsınızmı? O da dua kampaniyasına rəhbərlik edə bilər. Ona {campaign} kampaniyasına rəhbərlik etməyin necə olduğunu danışın və elə bu gün Prayer.Tools-u onunla bölüşün: [prayer.tools](https://prayer.tools)

**Hekayənizi eşitmək istərdik.** Bu e-poçta cavab yazın və necə keçdiyini bizə danışın.

> “Bir çox şahidlərin önündə məndən eşitdiyin sözləri başqalarına da öyrətməyə qadir olan sadiq adamlara həvalə et.” (2 Timoteyə 2:2)`
    }
  }
}

export default az
