import type { SeriesLanguage } from '../email-series'
import { LIST_OF_100_URL, PRAYER_CYCLE_URL } from './links'

const vi: SeriesLanguage = {
  common: {
    greeting: 'Chào {name},',
    greeting_none: 'Xin chào,',
    champion_reason: 'Bạn nhận được email này vì đã bắt đầu một chiến dịch cầu nguyện trên Prayer.Tools.',
    sign_off: '— {sender}'
  },
  emails: {
    // ── Ramadan intercessor ──
    'ramadan-i.why': {
      subject: 'Vì sao chúng ta cầu nguyện trong tháng Ramadan',
      preheader: 'Một tháng mà nhiều người Hồi giáo tìm kiếm Đức Chúa Trời hơn bất cứ lúc nào khác.',
      body: `![Một người đàn ông thờ phượng với hai tay giơ cao](image:worship-hands.jpg)

Cảm ơn bạn đã đăng ký cầu nguyện cùng {site} trong tháng Ramadan này. Chúng tôi sẽ gửi cho bạn vài email ngắn để giúp bạn chuẩn bị cầu nguyện.

## Vì sao cầu nguyện cho người Hồi giáo trong tháng Ramadan?

Nhịn ăn trong tháng Ramadan là một trong năm trụ cột của Hồi giáo. Trong khoảng 30 ngày, người Hồi giáo nhịn ăn từ lúc bình minh đến khi mặt trời lặn. Đây là thời gian nhiều người tìm kiếm Đức Chúa Trời theo cách họ không làm trong những tháng còn lại của năm. Vì thế, đây là thời điểm rất tốt để xin Đức Chúa Trời bày tỏ chính Ngài và lẽ thật của Ngài cho họ.

> "Các ngươi sẽ tìm ta, và gặp được, khi các ngươi tìm kiếm ta hết lòng." (Giê-rê-mi 29:13)

Cầu nguyện cũng thay đổi chính bạn: khi bạn cầu nguyện cho người Hồi giáo, Đức Chúa Trời làm tình yêu của bạn dành cho họ lớn lên và kéo bạn đến gần Ngài hơn.

## Thời gian cầu nguyện của bạn diễn ra thế nào

- Trước mỗi thời gian cầu nguyện, bạn sẽ nhận được lời nhắc kèm liên kết đến các đề tài cầu nguyện của ngày hôm đó.
- Hãy dành thời gian cầu nguyện ở trong sự hiện diện của Đức Chúa Trời, và để các đề tài cầu nguyện hướng dẫn lời cầu nguyện của bạn.
- Hãy cân nhắc mời người khác cầu nguyện cùng bạn.

Bạn cần thay đổi thời gian cầu nguyện hoặc lời nhắc?

[button: Quản lý thời gian cầu nguyện của tôi]({manage_url})`
    },
    'ramadan-i.expect': {
      subject: 'Điều bạn có thể mong đợi khi đến giờ cầu nguyện',
      preheader: 'Đề tài cầu nguyện mỗi ngày, đồng hồ hẹn giờ hướng dẫn bạn, và vài lời khuyên.',
      body: `![Ống nhòm nhìn ra mặt nước lúc hoàng hôn](image:looking-ahead.jpg)

Dù bạn đã cầu nguyện nhiều năm hay đây là điều mới mẻ với bạn, sau đây là những gì thời gian cầu nguyện trong tháng Ramadan của bạn sẽ diễn ra.

## Mỗi thời gian cầu nguyện

- **Một lời nhắc** được gửi đến trước mỗi thời gian cầu nguyện, kèm liên kết đến các đề tài cầu nguyện của ngày hôm đó.
- **Mỗi ngày có đề tài cầu nguyện riêng**, dựa trên Kinh Thánh và tập trung vào những người bạn đang cầu nguyện cho.
- **Đồng hồ hẹn giờ** trên trang cầu nguyện đếm ngược thời gian cầu nguyện của bạn và đổ chuông khi hết giờ. Mười lăm phút mỗi ngày, cộng lại khoảng 7½ giờ trong suốt tháng Ramadan.

Hãy tìm một nơi yên tĩnh mà bạn có thể quay lại, tắt tiếng điện thoại và mang theo Kinh Thánh. Đừng vội vàng: nếu bạn cầu nguyện lâu hơn 15 phút, thật tuyệt!

**Hãy ghi lại những gì Chúa làm.** Khi cầu nguyện, có thể bạn sẽ thấy một lời cầu nguyện được nhậm, cảm nhận sự bình an của Ngài, nhận được một lời hay một hình ảnh từ Ngài, hoặc có một tình yêu mới dành cho những người bạn đang cầu nguyện cho. Hãy ghi lại, và cân nhắc chia sẻ với một người khác những gì Chúa đã làm.

> "Song khi ngươi cầu nguyện, hãy vào phòng riêng, đóng cửa lại, rồi cầu nguyện Cha ngươi, ở nơi kín nhiệm đó; và Cha ngươi, là Đấng thấy trong chỗ kín nhiệm, sẽ thưởng cho ngươi." (Ma-thi-ơ 6:6)

[button: Mở trang cầu nguyện của tôi]({pray_url})`
    },
    'ramadan-i.invite': {
      subject: 'Ai có thể cầu nguyện cùng bạn?',
      preheader: 'Mỗi người tham gia làm tăng thêm những lời cầu nguyện dâng lên trước mặt Đức Chúa Trời.',
      body: `![Những người bạn đứng cạnh nhau trên sườn đồi lúc hoàng hôn](image:friends-together.jpg)

Cảm ơn bạn đã cầu nguyện cùng {site} trong tháng Ramadan này. Bạn có muốn mời một người cùng cầu nguyện với mình không?

Trong sách Khải Huyền, lời cầu nguyện của dân sự Đức Chúa Trời bay lên trước ngai Ngài như hương thơm. Mỗi người bạn mời làm tăng thêm của lễ ấy.

> "…mỗi kẻ cầm một cây đàn và những bình vàng đầy hương; đó là những lời cầu nguyện của các thánh." (Khải Huyền 5:8)

**Hãy hỏi Chúa xem bạn có thể mời ai.** Xem Ngài có nhắc bạn nhớ đến ai không:

- bạn bè và gia đình
- hội thánh hoặc nhóm nhỏ của bạn
- những người cùng làm việc hoặc cùng học với bạn

Vẫn đang tìm ý tưởng? [Danh sách 100 người](${LIST_OF_100_URL}) của Zúme giúp bạn ghi lại những người Đức Chúa Trời đã đặt quanh bạn.

Hãy cho họ biết vì sao bạn đăng ký, và gửi cho họ liên kết để họ cũng đăng ký. Mời người khác cùng cầu nguyện là một phần của việc làm môn đồ biết đào tạo môn đồ.

[button: Mời một người cùng cầu nguyện]({share_url})`
    },
    'ramadan-i.ready': {
      subject: 'Còn hai ngày nữa là đến tháng Ramadan',
      preheader: 'Vài điều cần làm trước thời gian cầu nguyện đầu tiên của bạn.',
      body: `![Một bàn tay đang viết nhật ký](image:journal.jpg)

Tháng Ramadan bắt đầu vào {starts_on}. Vài điều cần làm trước thời gian cầu nguyện đầu tiên của bạn:

- **Kiểm tra thời gian cầu nguyện**, và thêm vào lịch của bạn.
- **Chọn nơi cầu nguyện:** một nơi yên tĩnh mà bạn có thể quay lại mỗi lần.
- **Xin Chúa** chuẩn bị lòng bạn, và lòng của những người bạn đang cầu nguyện cho.

> "Phải bền đổ và tỉnh thức trong sự cầu nguyện, mà thêm sự tạ ơn vào." (Cô-lô-se 4:2)

[button: Quản lý thời gian cầu nguyện của tôi]({manage_url})`
    },
    'ramadan-i.together': {
      subject: 'Cùng nhau cầu nguyện',
      preheader: 'Bạn đã đăng ký cầu nguyện một mình. Đây là lý do nên cầu nguyện cùng người khác nữa.',
      body: `![Bàn tay của nhiều người khác nhau cùng đặt trên bàn](image:hands-together.jpg)

Có lẽ bạn đã đăng ký để cầu nguyện một mình. Bạn đã từng nghĩ đến việc cầu nguyện cùng một người khác trong tháng Ramadan này chưa?

Cùng nhau cầu nguyện giúp bạn bền bỉ, và cho người khác thấy cách cầu nguyện. Đó là cách môn đồ đào tạo môn đồ: không chỉ bằng cách cầu nguyện, mà còn bằng cách giúp người khác cầu nguyện.

## Ba cách để bắt đầu

- **Trong bữa ăn hoặc lúc uống cà phê:** cùng cầu nguyện theo các đề tài cầu nguyện trong ngày với một người bạn, đồng nghiệp hoặc gia đình.
- **Với nhóm nhỏ hoặc hội thánh của bạn:** chia sẻ các đề tài cầu nguyện và cầu nguyện cho những người mà chiến dịch của bạn đang cầu nguyện cho.
- **Trực tuyến:** mời người khác tham gia một cuộc gọi video ngắn để cùng cầu nguyện, một lần hoặc mỗi tuần trong tháng Ramadan.

> "Vì nơi nào có hai ba người nhân danh ta nhóm nhau lại, thì ta ở giữa họ." (Ma-thi-ơ 18:20)

[button: Mở trang cầu nguyện của tôi]({pray_url})`
    },
    'ramadan-i.beyond': {
      subject: 'Cầu nguyện không dừng lại khi tháng Ramadan kết thúc',
      preheader: 'Những cách để tiếp tục cầu nguyện, và tiếp tục tăng trưởng trong sự cầu nguyện.',
      body: `![Một bàn tay đang viết nhật ký](image:journal.jpg)

Cảm ơn bạn đã cầu nguyện suốt tháng Ramadan cùng {site}. Đức Chúa Trời đã nghe từng lời cầu nguyện của bạn.

Sự cầu nguyện cho các dân tộc không nhất thiết phải dừng lại ở đây:

- **Giữ thời gian cầu nguyện của bạn.** Thói quen bạn đã xây dựng là một món quà. Hãy giữ cùng một giờ mỗi ngày và cầu nguyện cho cùng những người ấy.
- **Tham gia một chiến dịch khác.** Các chiến dịch cầu nguyện diễn ra quanh năm, cho các dân tộc, nơi chốn và sự kiện.
- **Tiếp tục tăng trưởng trong sự cầu nguyện.** Chu kỳ Cầu nguyện hướng dẫn bạn qua 12 cách cầu nguyện mà Kinh Thánh dạy, mỗi cách năm phút. Hãy dùng cho riêng bạn, và chia sẻ với người mà bạn đang giúp bước theo Chúa Giê-xu.

> "Cầu nguyện không thôi." (1 Tê-sa-lô-ni-ca 5:17)

[button: Thử Chu kỳ Cầu nguyện](${PRAYER_CYCLE_URL})`
    },

    // ── General intercessor ──
    'general-i.why': {
      subject: 'Lời cầu nguyện của bạn thật quan trọng',
      preheader: 'Điều gì xảy ra khi bạn cầu nguyện, và thời gian cầu nguyện của bạn diễn ra thế nào.',
      body: `![Nhiều người thờ phượng với hai tay giơ cao](image:crowd-worship.jpg)

Cảm ơn bạn đã đăng ký cầu nguyện cùng {campaign}. Chúng tôi sẽ gửi cho bạn vài email ngắn để giúp bạn chuẩn bị cầu nguyện.

Khi bạn cầu nguyện, Đức Chúa Trời hành động trong những con người và nơi chốn bạn cầu nguyện cho. Ngài cũng hành động trong chính bạn: cầu nguyện cho người khác làm tình yêu của bạn dành cho họ lớn lên và kéo bạn đến gần Ngài hơn.

> "Vậy, trước hết mọi sự ta dặn rằng, phải khẩn nguyện, cầu xin, kêu van, tạ ơn cho mọi người." (1 Ti-mô-thê 2:1)

## Thời gian cầu nguyện của bạn diễn ra thế nào

- Trước mỗi thời gian cầu nguyện, bạn sẽ nhận được lời nhắc kèm liên kết đến các đề tài cầu nguyện cho lần cầu nguyện đó.
- Hãy dành thời gian cầu nguyện ở trong sự hiện diện của Đức Chúa Trời, và để các đề tài cầu nguyện hướng dẫn lời cầu nguyện của bạn.
- Hãy cân nhắc mời người khác cầu nguyện cùng bạn.

Bạn cần thay đổi thời gian cầu nguyện hoặc lời nhắc?

[button: Quản lý thời gian cầu nguyện của tôi]({manage_url})`
    },
    'general-i.expect': {
      subject: 'Tận dụng tốt nhất thời gian cầu nguyện',
      preheader: 'Vài điều giúp ích, và lý do nên ghi lại những gì Chúa làm.',
      body: `![Ống nhòm nhìn ra mặt nước lúc hoàng hôn](image:looking-ahead.jpg)

Dù bạn đã cầu nguyện nhiều năm hay đây là điều mới mẻ với bạn, vài điều sau đây sẽ giúp ích.

## Bí quyết cho một thời gian cầu nguyện tốt

- Tìm một nơi yên tĩnh mà bạn có thể quay lại mỗi lần.
- Tắt thông báo trên điện thoại.
- Mang theo Kinh Thánh, và đọc chậm rãi các câu Kinh Thánh trong đề tài cầu nguyện.
- Đừng vội vàng. Nếu bạn cầu nguyện lâu hơn dự định, thật tuyệt!

**Hãy ghi lại những gì Chúa làm.** Khi cầu nguyện, có thể bạn sẽ thấy một lời cầu nguyện được nhậm, cảm nhận sự bình an của Ngài, nhận được một lời hay một hình ảnh từ Ngài, hoặc có một tình yêu mới dành cho những người bạn đang cầu nguyện cho. Hãy ghi lại, và cân nhắc chia sẻ với một người khác những gì Chúa đã làm.

> "Song khi ngươi cầu nguyện, hãy vào phòng riêng, đóng cửa lại, rồi cầu nguyện Cha ngươi, ở nơi kín nhiệm đó; và Cha ngươi, là Đấng thấy trong chỗ kín nhiệm, sẽ thưởng cho ngươi." (Ma-thi-ơ 6:6)

[button: Mở trang cầu nguyện của tôi]({pray_url})`
    },
    'general-i.invite': {
      subject: 'Ai có thể cầu nguyện cùng bạn?',
      preheader: 'Mỗi người tham gia làm tăng thêm những lời cầu nguyện dâng lên trước mặt Đức Chúa Trời.',
      body: `![Những người bạn đứng cạnh nhau trên sườn đồi lúc hoàng hôn](image:friends-together.jpg)

Cảm ơn bạn đã cầu nguyện cùng {campaign}. Bạn có muốn mời một người cùng cầu nguyện với mình không?

Trong sách Khải Huyền, lời cầu nguyện của dân sự Đức Chúa Trời bay lên trước ngai Ngài như hương thơm. Mỗi người bạn mời làm tăng thêm của lễ ấy.

> "…mỗi kẻ cầm một cây đàn và những bình vàng đầy hương; đó là những lời cầu nguyện của các thánh." (Khải Huyền 5:8)

**Hãy hỏi Chúa xem bạn có thể mời ai.** Xem Ngài có nhắc bạn nhớ đến ai không:

- bạn bè và gia đình
- hội thánh hoặc nhóm nhỏ của bạn
- những người cùng làm việc hoặc cùng học với bạn

Nếu chưa nghĩ ra ai, [Danh sách 100 người](${LIST_OF_100_URL}) của Zúme giúp bạn ghi lại những người Đức Chúa Trời đã đặt quanh bạn.

Hãy cho họ biết vì sao bạn đăng ký, và gửi cho họ liên kết để họ cũng đăng ký. Mời người khác cùng cầu nguyện là một phần của việc làm môn đồ biết đào tạo môn đồ.

[button: Mời một người cùng cầu nguyện]({share_url})`
    },
    'general-i.together': {
      subject: 'Cùng nhau cầu nguyện',
      preheader: 'Bạn đã đăng ký cầu nguyện một mình. Đây là lý do nên cầu nguyện cùng người khác nữa.',
      body: `![Bàn tay của nhiều người khác nhau cùng đặt trên bàn](image:hands-together.jpg)

Có lẽ bạn đã đăng ký để cầu nguyện một mình. Bạn đã từng nghĩ đến việc cầu nguyện cùng một người khác chưa?

Cùng nhau cầu nguyện giúp bạn bền bỉ, và cho người khác thấy cách cầu nguyện. Đó là cách môn đồ đào tạo môn đồ: không chỉ bằng cách cầu nguyện, mà còn bằng cách giúp người khác cầu nguyện.

## Ba cách để bắt đầu

- **Trong bữa ăn hoặc lúc uống cà phê:** cùng cầu nguyện theo các đề tài cầu nguyện với một người bạn, đồng nghiệp hoặc gia đình.
- **Với nhóm nhỏ hoặc hội thánh của bạn:** chia sẻ các đề tài cầu nguyện và cầu nguyện cho những người mà chiến dịch của bạn đang cầu nguyện cho.
- **Trực tuyến:** mời người khác tham gia một cuộc gọi video ngắn để cùng cầu nguyện, một lần hoặc mỗi tuần.

> "Vì nơi nào có hai ba người nhân danh ta nhóm nhau lại, thì ta ở giữa họ." (Ma-thi-ơ 18:20)

[button: Mở trang cầu nguyện của tôi]({pray_url})`
    },
    'general-i.deeper': {
      subject: 'Tăng trưởng trong sự cầu nguyện',
      preheader: 'Một cách để tiếp tục tăng trưởng trong sự cầu nguyện.',
      body: `![Một bàn tay đang viết nhật ký](image:journal.jpg)

Cảm ơn bạn đã cầu nguyện cùng {campaign}. Đức Chúa Trời đã nghe từng lời cầu nguyện của bạn.

Đây là một cách để tiếp tục tăng trưởng trong sự cầu nguyện: **Chu kỳ Cầu nguyện** hướng dẫn bạn qua 12 cách cầu nguyện mà Kinh Thánh dạy, mỗi cách năm phút. Khi kết thúc, bạn sẽ cầu nguyện được trọn một giờ. Hãy dùng cho riêng bạn, và chia sẻ với người mà bạn đang giúp bước theo Chúa Giê-xu.

> "Lạy Chúa, xin dạy chúng tôi cầu nguyện, cũng như Giăng đã dạy môn đồ mình." (Lu-ca 11:1)

[button: Thử Chu kỳ Cầu nguyện](${PRAYER_CYCLE_URL})`
    },

    // ── Ramadan champion ──
    'ramadan-c.welcome': {
      subject: 'Chào mừng bạn, người lãnh đạo chiến dịch cầu nguyện',
      preheader: 'Cảm ơn bạn đã bắt đầu một chiến dịch Ramadan. Đây là cách chuẩn bị cho chiến dịch.',
      body: `![Một người đàn ông thờ phượng với hai tay giơ cao](image:worship-hands.jpg)

::: goal people
Cảm ơn bạn đã bắt đầu một chiến dịch Ramadan trên {site}! Bạn đã cùng với những người lãnh đạo chiến dịch khắp thế giới quy tụ mọi người cầu nguyện cho người Hồi giáo trong tháng Ramadan.
:::

::: goal prayer_time
Cảm ơn bạn đã bắt đầu một chiến dịch Ramadan trên {site}! Bạn đã cùng với những người lãnh đạo chiến dịch khắp thế giới quy tụ nhiều giờ cầu nguyện mỗi ngày cho người Hồi giáo trong tháng Ramadan.
:::

::: goal coverage
Cảm ơn bạn đã bắt đầu một chiến dịch Ramadan trên {site}! Bạn đã cùng với những người lãnh đạo chiến dịch khắp thế giới quy tụ mọi người cầu nguyện 24/7 cho người Hồi giáo trong tháng Ramadan.
:::

Là người lãnh đạo chiến dịch, bạn không chỉ mời mọi người cầu nguyện: bạn giúp người khác học cách cầu nguyện. Đó là môn đồ hóa, và đó là cốt lõi của Prayer.Tools.

## Bắt đầu

1. **Trang chủ của bạn.** Đây là trang bạn chia sẻ. Hãy thêm khải tượng của bạn và một tấm ảnh trong [Landing page]({landing_url}).
2. **Nội dung cầu nguyện của bạn.** Đây là các đề tài cầu nguyện mà những người cầu nguyện của bạn sẽ thấy mỗi lần cầu nguyện. Prayer.Tools cung cấp nội dung cho 30 ngày Ramadan. Nếu bạn chưa thấy nội dung của năm nay, nghĩa là nội dung vẫn đang được chuẩn bị. Bạn cũng có thể tự thêm nội dung trong [Content]({content_url}).
3. **Đội ngũ của bạn.** Mời người khác giúp bạn trong [Team]({team_url}).
4. **Chính bạn hãy đăng ký cầu nguyện** trên [trang chiến dịch của bạn]({campaign_url}). Bạn sẽ nhận được những email giống như những người cầu nguyện của bạn, và có thể xem tất cả trong [Email series]({email_series_url}).

Chiến dịch của bạn cũng có thể hiển thị bằng các ngôn ngữ khác: hãy bật chúng trong [Settings]({settings_url}), ở mục Languages and time zone.

> "Vậy, hãy cầu xin chủ mùa gặt sai con gặt đến trong mùa mình." (Ma-thi-ơ 9:38)

[button: Mở trang web của bạn]({site_admin_url})`
    },
    'ramadan-c.mobilize': {
      subject: 'Mời mọi người cầu nguyện',
      preheader: 'Những người bạn quen biết là một khởi đầu. Đây là cách để vươn xa hơn.',
      body: `![Nhiều người thờ phượng với hai tay giơ cao](image:crowd-worship.jpg)

Khi trang chủ của bạn đã sẵn sàng, đã đến lúc mời mọi người cầu nguyện cho dân tộc Hồi giáo mà Đức Chúa Trời đã đặt trên lòng bạn.

::: goal people
**Hãy nêu con số của bạn.** Chiến dịch của bạn đếm số người đăng ký cầu nguyện. Khi mời, hãy cho mọi người biết bạn đặt mục tiêu bao nhiêu người: một con số rõ ràng giúp họ thấy mình là một phần của điều lớn hơn.
:::

::: goal prayer_time
**Hãy nghĩ theo số giờ cầu nguyện.** Chiến dịch của bạn cộng dồn thời gian cầu nguyện mà mọi người cam kết mỗi ngày. Mỗi thời gian cầu nguyện đều có giá trị: bốn người, mỗi người cầu nguyện 15 phút, là một giờ cầu nguyện mỗi ngày.
:::

::: goal coverage
**Bạn cần bao nhiêu người?** Cần 96 người, mỗi người cầu nguyện 15 phút mỗi ngày, để phủ kín cả 24 giờ. Một số giờ rất khó lấp đầy, nhất là lúc nửa đêm khi phần lớn người cầu nguyện của bạn sống cùng một nơi, vì vậy hãy đặt mục tiêu khoảng 200 người. Hãy tìm cả những mạng lưới ở các múi giờ khác, chẳng hạn một hội thánh ở bên kia trái đất.
:::

Mời những người bạn quen biết là một khởi đầu tốt, nhưng thường chưa đủ để lấp đầy một chiến dịch. Hãy nhờ các mục sư, giáo sĩ và bạn bè mời cả mạng lưới của họ nữa.

## Danh sách của bạn có những ai?

::: goal people, prayer_time
- Những người đã từng cầu nguyện với bạn
- Hội thánh hoặc nhóm nhỏ của bạn
- Các tổ chức truyền giáo, mục vụ và mạng lưới cầu nguyện
- Bạn bè và đồng công ở các nước khác
:::

::: goal coverage
- Những người đã từng cầu nguyện với bạn
- Hội thánh hoặc nhóm nhỏ của bạn
- Các tổ chức truyền giáo, mục vụ và mạng lưới cầu nguyện
- Bạn bè và đồng công ở các nước khác, những người có thể cầu nguyện khi nơi bạn đang là ban đêm
:::

Vẫn đang tìm ý tưởng? [Danh sách 100 người](${LIST_OF_100_URL}) của Zúme giúp bạn ghi lại mọi người mà Đức Chúa Trời đã đặt quanh bạn.

**Hãy kể một câu chuyện khi mời.** Một lần Đức Chúa Trời đã nhậm lời cầu nguyện sẽ giúp mọi người thấy vì sao điều này quan trọng. Hãy dẫn họ đến trang chủ của bạn, mời họ đăng ký cầu nguyện 15 phút mỗi ngày trong tháng Ramadan, và nhờ họ mời thêm người khác nữa.

> "Ai nấy hãy coi sóc nhau để khuyên giục về lòng yêu thương và việc tốt lành." (Hê-bơ-rơ 10:24)

[button: Mở trang chủ của bạn]({landing_url})`
    },
    'ramadan-c.team': {
      subject: 'Đừng làm một mình',
      preheader: 'Bốn người có thể giúp bạn lãnh đạo chiến dịch Ramadan.',
      body: `![Bàn tay của nhiều người khác nhau cùng đặt trên bàn](image:hands-together.jpg)

Bạn không cần phải lãnh đạo chiến dịch Ramadan một mình. Hãy tìm những người có thể giúp đỡ:

- **Người vận động hội thánh:** ai trong hội thánh của bạn có thể kêu gọi mọi người cầu nguyện?
- **Người tạo nội dung:** ai có thể làm hình ảnh hoặc video về những người bạn đang cầu nguyện cho?
- **Người hỗ trợ kỹ thuật:** ai có thể giúp những người cầu nguyện khi họ gặp khó khăn?
- **Người hỗ trợ dịch thuật:** ai có thể giúp với nội dung cầu nguyện bằng một ngôn ngữ khác?

Hãy mời họ trong [Team]({team_url}). Họ sẽ có thể giúp với trang chủ, nội dung và email.

**Hãy cầu nguyện cho những người cầu nguyện của bạn mỗi ngày**, để Đức Chúa Trời hành động trong lòng họ qua chiến dịch này.

> "A-rôn và Hu-rơ bèn lấy đá kê cho người ngồi, rồi ở hai bên đỡ tay người lên; tay người chẳng lay động cho đến khi mặt trời lặn." (Xuất Ê-díp-tô Ký 17:12)

[button: Mời đội ngũ của bạn]({team_url})`
    },
    'ramadan-c.multiply': {
      subject: 'Còn ai có thể lãnh đạo một chiến dịch Ramadan?',
      preheader: 'Hãy chia sẻ Prayer.Tools với người mang gánh nặng cho một dân tộc Hồi giáo.',
      body: `![Những người bạn đứng cạnh nhau trên sườn đồi lúc hoàng hôn](image:friends-together.jpg)

Bạn có biết ai mang gánh nặng trong lòng cho một dân tộc hay một nơi chốn Hồi giáo không? Họ cũng có thể lãnh đạo chiến dịch cầu nguyện Ramadan của riêng mình.

Hãy kể cho họ nghe việc lãnh đạo chiến dịch của bạn ra sao, và chia sẻ Prayer.Tools với họ ngay hôm nay: [prayer.tools](https://prayer.tools)

> "Những điều con đã nghe nơi ta ở trước mặt nhiều người chứng, hãy giao phó cho mấy người trung thành, cũng có tài dạy dỗ kẻ khác." (2 Ti-mô-thê 2:2)`
    },
    'ramadan-c.gaps': {
      subject: 'Còn một tuần nữa',
      preheader: 'Xem bạn đã gần mục tiêu đến đâu, và cách để đạt được.',
      body: `![Đôi tay nâng quả địa cầu trong nắng chiều](image:globe-in-hand.jpg)

Tháng Ramadan bắt đầu vào {starts_on}. Đây là cách tận dụng tốt nhất tuần cuối cùng.

::: goal people
**Xem bạn đã gần mục tiêu đến đâu.** [Stats]({stats_url}) cho thấy số người đã đăng ký đến nay, so với mục tiêu của bạn.

## Đạt được mục tiêu

- Nhờ mỗi người đã đăng ký mời thêm một người nữa.
- Mời một nhóm nhỏ hoặc hội thánh cùng nhau đăng ký.
- Chia sẻ trang chủ của bạn thêm một lần nữa, nói rõ bạn còn cần thêm bao nhiêu người.
:::

::: goal prayer_time
**Xem bạn đã gần mục tiêu đến đâu.** [Stats]({stats_url}) cho thấy tổng thời gian cầu nguyện mọi người đã cam kết mỗi ngày, so với mục tiêu của bạn.

## Đạt được mục tiêu

- Nhờ mỗi người đã đăng ký mời thêm một người nữa. Mỗi thời gian cầu nguyện mới đều làm tăng tổng số.
- Mời một nhóm nhỏ hoặc hội thánh cùng nhau nhận một giờ mỗi ngày.
- Chia sẻ trang chủ của bạn thêm một lần nữa, nói rõ còn cần thêm bao nhiêu thời gian cầu nguyện.
:::

::: goal coverage
**Xem những giờ nào còn trống.** [Stats]({stats_url}) cho thấy những giờ nào trong ngày đã có người cầu nguyện, và những giờ nào còn trống. Nửa đêm thường là lúc khó lấp đầy nhất.

## Lấp đầy những giờ trống

- Nhờ một người ở nước ngoài nhận các giờ ban đêm của bạn. Lúc đó ở nơi họ là ban ngày.
- Mời một nhóm nhỏ hoặc hội thánh cùng nhau nhận một khung giờ.
- Chia sẻ trang chủ của bạn thêm một lần nữa, nêu rõ những giờ còn trống.
:::

**Chuẩn bị cho những người cầu nguyện.** Hãy gửi cho mọi người đã đăng ký một lời nhắn ngắn từ [Email]({email_url}): cảm ơn họ, nhắc họ khi nào chiến dịch bắt đầu, và nhờ họ mời thêm một người nữa.

> "Hỡi Giê-ru-sa-lem, ta đã đặt các vọng canh trên thành ngươi; cả ngày và đêm chúng nó chẳng hề im lặng." (Ê-sai 62:6)

[button: Mở Stats]({stats_url})`
    },
    'ramadan-c.keep-going': {
      subject: 'Tiếp tục cầu nguyện sau tháng Ramadan',
      preheader: 'Những gì người cầu nguyện của bạn nhận được khi tháng Ramadan kết thúc, và bước tiếp theo.',
      body: `![Ống nhòm nhìn ra mặt nước lúc hoàng hôn](image:looking-ahead.jpg)

Còn một tuần nữa là tháng Ramadan kết thúc. Hãy nghĩ trước xem những người đang cầu nguyện cùng bạn có thể tiếp tục cầu nguyện thế nào sau khi tháng này qua đi.

Khi một chiến dịch kết thúc, mọi người cầu nguyện đều nhận được một email cảm ơn: số lần họ đã cầu nguyện, lời nhắn của bạn, và một nút bấm. Sau đó, trang chiến dịch sẽ mời họ chia sẻ câu chuyện về những gì Đức Chúa Trời đã làm.

## Trước khi tháng Ramadan kết thúc

- **Viết lời cảm ơn của bạn.** Trong [Campaigns]({campaigns_url}), mở chiến dịch và điền vào mục Thank-you message.
- **Chọn bước tiếp theo.** Nút bấm có thể mời họ đến chiến dịch tiếp theo của bạn, hoặc dẫn họ đến hội thánh của bạn, một nhóm, hay một nỗ lực cầu nguyện khác.
- **Lên kế hoạch chia sẻ những câu chuyện** mọi người gửi về.

Prayer.Tools ra đời vì mục đích môn đồ hóa qua sự cầu nguyện. Sự cầu nguyện thay đổi những con người và nơi chốn mà chúng ta cầu thay, và cũng thay đổi chính chúng ta khi cầu nguyện.

> "Chớ mệt nhọc về sự làm lành, vì nếu chúng ta không trễ nải, thì đến kỳ chúng ta sẽ gặt." (Ga-la-ti 6:9)

[button: Viết lời cảm ơn của bạn]({campaigns_url})`
    },
    'ramadan-c.beyond': {
      subject: 'Cảm ơn bạn đã dẫn dắt sự cầu nguyện trong tháng Ramadan này',
      preheader: 'Câu chuyện của bạn, và điều có thể đến tiếp theo.',
      body: `![Đại Thánh đường Hồi giáo ở Mecca](image:mecca.jpg)

Cảm ơn bạn đã dẫn dắt sự cầu nguyện trong tháng Ramadan này cùng {site}. Chỉ Đức Chúa Trời biết hết mọi điều những lời cầu nguyện ấy đã làm được.

**Chúng tôi rất muốn nghe câu chuyện của bạn.** Hãy trả lời email này và kể cho chúng tôi nghe mọi việc đã diễn ra thế nào.

## Điều có thể đến tiếp theo

- **Một chiến dịch ngắn quanh dịp lễ Eid al-Adha**, khoảng hai tháng sau tháng Ramadan.
- **Một chiến dịch liên tục**, trong đó những người cầu nguyện giữ thời gian cầu nguyện của họ và bạn viết đề tài cầu nguyện cho họ.
- **Chiến dịch của một người khác vào tháng Ramadan tới.** Hãy chia sẻ Prayer.Tools với người có thể lãnh đạo một chiến dịch: [prayer.tools](https://prayer.tools)

> "Hãy thuật sự vinh hiển Ngài giữa các nước, Truyền các công việc lạ lùng Ngài giữa các dân." (Thi Thiên 96:3)

[button: Bắt đầu một chiến dịch mới]({campaigns_url})`
    },

    // ── General champion ──
    'general-c.welcome': {
      subject: 'Chào mừng bạn, người lãnh đạo chiến dịch cầu nguyện',
      preheader: 'Cảm ơn bạn đã bắt đầu {campaign}. Đây là cách chuẩn bị cho chiến dịch.',
      body: `![Một người đàn ông thờ phượng với hai tay giơ cao](image:worship-hands.jpg)

Cảm ơn bạn đã bắt đầu {campaign}! Bạn đã cùng với những người lãnh đạo chiến dịch khắp thế giới quy tụ mọi người cầu nguyện cho các dân tộc, nơi chốn và sự kiện.

Là người lãnh đạo chiến dịch, bạn không chỉ mời mọi người cầu nguyện: bạn giúp người khác học cách cầu nguyện. Đó là môn đồ hóa, và đó là cốt lõi của Prayer.Tools.

## Bắt đầu

1. **Trang chủ của bạn.** Đây là trang bạn chia sẻ. Hãy thêm khải tượng của bạn và một tấm ảnh trong [Landing page]({landing_url}).
2. **Nội dung cầu nguyện của bạn.** Đây là các đề tài cầu nguyện mà những người cầu nguyện của bạn sẽ thấy mỗi lần cầu nguyện. Hãy tự viết hoặc dùng một thư viện trong [Content]({content_url}).
3. **Đội ngũ của bạn.** Mời người khác giúp bạn trong [Team]({team_url}).
4. **Chính bạn hãy đăng ký cầu nguyện** trên [trang chiến dịch của bạn]({campaign_url}). Bạn sẽ nhận được những email giống như những người cầu nguyện của bạn, và có thể xem tất cả trong [Email series]({email_series_url}).

Chiến dịch của bạn cũng có thể hiển thị bằng các ngôn ngữ khác: hãy bật chúng trong [Settings]({settings_url}), ở mục Languages and time zone.

> "Vậy, hãy cầu xin chủ mùa gặt sai con gặt đến trong mùa mình." (Ma-thi-ơ 9:38)

[button: Mở trang web của bạn]({site_admin_url})`
    },
    'general-c.mobilize': {
      subject: 'Mời mọi người cầu nguyện',
      preheader: 'Những người bạn quen biết là một khởi đầu. Đây là cách để vươn xa hơn.',
      body: `![Nhiều người thờ phượng với hai tay giơ cao](image:crowd-worship.jpg)

Khi trang chủ của bạn đã sẵn sàng, đã đến lúc mời mọi người cầu nguyện.

Mời những người bạn quen biết là một khởi đầu tốt, nhưng thường chưa đủ để lấp đầy một chiến dịch. Hãy nhờ các mục sư, giáo sĩ và bạn bè mời cả mạng lưới của họ nữa.

## Danh sách của bạn có những ai?

::: goal people, prayer_time
- Những người đã từng cầu nguyện với bạn
- Hội thánh hoặc nhóm nhỏ của bạn
- Các tổ chức truyền giáo, mục vụ và mạng lưới cầu nguyện
- Bạn bè và đồng công ở các nước khác
:::

::: goal coverage
- Những người đã từng cầu nguyện với bạn
- Hội thánh hoặc nhóm nhỏ của bạn
- Các tổ chức truyền giáo, mục vụ và mạng lưới cầu nguyện
- Bạn bè và đồng công ở các nước khác, những người có thể cầu nguyện khi nơi bạn đang là ban đêm
:::

Vẫn đang tìm ý tưởng? [Danh sách 100 người](${LIST_OF_100_URL}) của Zúme giúp bạn ghi lại mọi người mà Đức Chúa Trời đã đặt quanh bạn.

**Hãy kể một câu chuyện khi mời.** Một lần Đức Chúa Trời đã nhậm lời cầu nguyện sẽ giúp mọi người thấy vì sao điều này quan trọng. Hãy dẫn họ đến trang chủ của bạn, mời họ đăng ký một thời gian cầu nguyện, và nhờ họ mời thêm người khác nữa.

> "Ai nấy hãy coi sóc nhau để khuyên giục về lòng yêu thương và việc tốt lành." (Hê-bơ-rơ 10:24)

[button: Mở trang chủ của bạn]({landing_url})`
    },
    'general-c.team': {
      subject: 'Đừng làm một mình',
      preheader: 'Bốn người có thể giúp bạn lãnh đạo chiến dịch.',
      body: `![Bàn tay của nhiều người khác nhau cùng đặt trên bàn](image:hands-together.jpg)

Bạn không cần phải lãnh đạo {campaign} một mình. Hãy tìm những người có thể giúp đỡ:

- **Người vận động hội thánh:** ai trong hội thánh của bạn có thể kêu gọi mọi người cầu nguyện?
- **Người tạo nội dung:** ai có thể làm hình ảnh hoặc video về những người bạn đang cầu nguyện cho?
- **Người hỗ trợ kỹ thuật:** ai có thể giúp những người cầu nguyện khi họ gặp khó khăn?
- **Người hỗ trợ dịch thuật:** ai có thể giúp với nội dung cầu nguyện bằng một ngôn ngữ khác?

Hãy mời họ trong [Team]({team_url}). Họ sẽ có thể giúp với trang chủ, nội dung và email.

**Hãy cầu nguyện cho những người cầu nguyện của bạn mỗi ngày**, để Đức Chúa Trời hành động trong lòng họ qua chiến dịch này.

> "A-rôn và Hu-rơ bèn lấy đá kê cho người ngồi, rồi ở hai bên đỡ tay người lên; tay người chẳng lay động cho đến khi mặt trời lặn." (Xuất Ê-díp-tô Ký 17:12)

[button: Mời đội ngũ của bạn]({team_url})`
    },
    'general-c.anticipate': {
      subject: 'Tiếp tục cầu nguyện',
      preheader: 'Những gì người cầu nguyện của bạn nhận được khi chiến dịch kết thúc, và bước tiếp theo.',
      body: `![Ống nhòm nhìn ra mặt nước lúc hoàng hôn](image:looking-ahead.jpg)

Hãy nghĩ trước xem những người đang cầu nguyện cùng {campaign} có thể tiếp tục cầu nguyện thế nào khi chiến dịch kết thúc.

Khi một chiến dịch kết thúc, mọi người cầu nguyện đều nhận được một email cảm ơn: số lần họ đã cầu nguyện, lời nhắn của bạn, và một nút bấm. Sau đó, trang chiến dịch sẽ mời họ chia sẻ câu chuyện về những gì Đức Chúa Trời đã làm.

## Trước khi chiến dịch kết thúc

- **Viết lời cảm ơn của bạn.** Trong [Campaigns]({campaigns_url}), mở chiến dịch và điền vào mục Thank-you message.
- **Chọn bước tiếp theo.** Nút bấm có thể mời họ đến chiến dịch tiếp theo của bạn, hoặc dẫn họ đến hội thánh của bạn, một nhóm, hay một nỗ lực cầu nguyện khác.
- **Lên kế hoạch chia sẻ những câu chuyện** mọi người gửi về.

Prayer.Tools ra đời vì mục đích môn đồ hóa qua sự cầu nguyện. Sự cầu nguyện thay đổi những con người và nơi chốn mà chúng ta cầu thay, và cũng thay đổi chính chúng ta khi cầu nguyện.

> "Chớ mệt nhọc về sự làm lành, vì nếu chúng ta không trễ nải, thì đến kỳ chúng ta sẽ gặt." (Ga-la-ti 6:9)

[button: Viết lời cảm ơn của bạn]({campaigns_url})`
    },
    'general-c.multiply': {
      subject: 'Còn ai có thể lãnh đạo một chiến dịch?',
      preheader: 'Hãy chia sẻ Prayer.Tools với người mang gánh nặng cho một dân tộc hay một nơi chốn.',
      body: `![Những người bạn đứng cạnh nhau trên sườn đồi lúc hoàng hôn](image:friends-together.jpg)

Cảm ơn bạn đã dẫn dắt sự cầu nguyện cùng {campaign}. Chỉ Đức Chúa Trời biết hết mọi điều những lời cầu nguyện ấy đã làm được.

Bạn có biết ai mang gánh nặng trong lòng cho một dân tộc, một nơi chốn hay một sự kiện không? Họ cũng có thể lãnh đạo một chiến dịch cầu nguyện. Hãy kể cho họ nghe việc lãnh đạo {campaign} của bạn ra sao, và chia sẻ Prayer.Tools với họ ngay hôm nay: [prayer.tools](https://prayer.tools)

**Chúng tôi rất muốn nghe câu chuyện của bạn.** Hãy trả lời email này và kể cho chúng tôi nghe mọi việc đã diễn ra thế nào.

> "Những điều con đã nghe nơi ta ở trước mặt nhiều người chứng, hãy giao phó cho mấy người trung thành, cũng có tài dạy dỗ kẻ khác." (2 Ti-mô-thê 2:2)`
    }
  }
}

export default vi
