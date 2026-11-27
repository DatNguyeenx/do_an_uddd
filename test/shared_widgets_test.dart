import 'package:do_an/models/place.dart';
import 'package:do_an/models/post.dart';
import 'package:do_an/theme/app_theme.dart';
import 'package:do_an/widgets/app_button.dart';
import 'package:do_an/widgets/app_filter_chip.dart';
import 'package:do_an/widgets/app_network_image.dart';
import 'package:do_an/widgets/app_text_field.dart';
import 'package:do_an/widgets/community_post_card.dart';
import 'package:do_an/widgets/empty_state.dart';
import 'package:do_an/widgets/error_banner.dart';
import 'package:do_an/widgets/featured_place_card.dart';
import 'package:do_an/widgets/loading_skeleton.dart';
import 'package:do_an/widgets/menu_tile.dart';
import 'package:do_an/widgets/place_card.dart';
import 'package:do_an/widgets/post_tile.dart';
import 'package:do_an/widgets/section_header.dart';
import 'package:do_an/widgets/stat_tile.dart';
import 'package:do_an/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _place = Place(
  id: 'p1',
  name: 'Vịnh Hạ Long',
  location: 'Quảng Ninh',
  category: 'Biển',
  rating: 4.8,
  reviewCount: 130,
  description: 'Di sản thiên nhiên thế giới',
  imageUrl: '',
);

Post _post({String? imageUrl, bool liked = false}) => Post(
  id: 'b1',
  title: 'Kinh nghiệm du lịch Vịnh Hạ Long tự túc từ A đến Z',
  author: 'Hoàng Nam',
  summary: 'Tóm tắt',
  content: List.filled(450, 'chữ').join(' '),
  categories: const ['Kinh nghiệm'],
  imageUrl: imageUrl,
  isLiked: liked,
  likeCount: liked ? 3 : 2,
  createdAt: DateTime(2026, 9, 1),
);

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double textScale = 1,
  double width = 360,
}) async {
  tester.view.physicalSize = Size(width * 2, 1600);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(
          size: Size(width, 800),
          textScaler: TextScaler.linear(textScale),
          disableAnimations: true,
        ),
        child: Scaffold(
          body: SingleChildScrollView(padding: AppSpace.screen, child: child),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  group('PlaceCard', () {
    testWidgets('hiện tên, điểm, thông tin và bấm tim gọi callback', (
      tester,
    ) async {
      var taps = 0;
      var toggles = 0;
      await _pump(
        tester,
        PlaceCard(
          place: _place,
          onTap: () => taps++,
          onToggleFavorite: () => toggles++,
          extraInfo: '2,4 km',
        ),
      );
      expect(find.text('Vịnh Hạ Long'), findsOneWidget);
      expect(find.text('4.8'), findsOneWidget);
      expect(find.textContaining('130 đánh giá'), findsOneWidget);
      expect(find.textContaining('2,4 km'), findsOneWidget);

      await tester.tap(find.byTooltip('Yêu thích'));
      await tester.tap(find.text('Vịnh Hạ Long'));
      expect(toggles, 1);
      expect(taps, 1);
    });

    testWidgets('không có callback tim thì ẩn nút', (tester) async {
      await _pump(tester, PlaceCard(place: _place, onTap: () {}));
      expect(find.byTooltip('Yêu thích'), findsNothing);
    });

    testWidgets('đã yêu thích thì tooltip là Bỏ yêu thích', (tester) async {
      await _pump(
        tester,
        PlaceCard(
          place: _place,
          onTap: () {},
          isFavorite: true,
          onToggleFavorite: () {},
        ),
      );
      expect(find.byTooltip('Bỏ yêu thích'), findsOneWidget);
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    });
  });

  testWidgets('FeaturedPlaceCard hiện tên trên ảnh', (tester) async {
    await _pump(tester, FeaturedPlaceCard(place: _place, onTap: () {}));
    expect(find.text('Vịnh Hạ Long'), findsOneWidget);
    expect(find.text('Quảng Ninh · Biển'), findsOneWidget);
  });

  group('PostTile', () {
    test('ước lượng phút đọc', () {
      expect(PostTile.readingMinutes(''), 1);
      expect(PostTile.readingMinutes(List.filled(450, 'a').join(' ')), 3);
    });

    testWidgets('hiện loại bài, tác giả và phút đọc', (tester) async {
      var taps = 0;
      await _pump(tester, PostTile(post: _post(), onTap: () => taps++));
      expect(find.text('Kinh nghiệm'), findsOneWidget);
      expect(find.textContaining('Hoàng Nam'), findsOneWidget);
      expect(find.textContaining('3 phút đọc'), findsOneWidget);
      await tester.tap(find.byType(PostTile));
      expect(taps, 1);
    });
  });

  group('CommunityPostCard', () {
    testWidgets('không có ảnh thì không vẽ khung ảnh', (tester) async {
      await _pump(
        tester,
        CommunityPostCard(
          post: _post(),
          commentCount: 4,
          onTap: () {},
          onLike: () {},
          onComment: () {},
          onBookmark: () {},
        ),
      );
      expect(find.byType(AppNetworkImage), findsNothing);
      expect(find.text('4'), findsOneWidget);
      expect(
        find.text('N'),
        findsOneWidget,
        reason: 'chữ cái đầu của tên cuối',
      );
    });

    testWidgets('bấm các nút thao tác gọi đúng callback', (tester) async {
      final calls = <String>[];
      await _pump(
        tester,
        CommunityPostCard(
          post: _post(imageUrl: 'https://example.com/a.jpg', liked: true),
          commentCount: 0,
          onTap: () => calls.add('mở'),
          onLike: () => calls.add('thích'),
          onComment: () => calls.add('bình luận'),
          onBookmark: () => calls.add('lưu'),
          onShare: () => calls.add('chia sẻ'),
        ),
      );
      expect(find.byType(AppNetworkImage), findsOneWidget);
      await tester.tap(find.byTooltip('Bỏ thích'));
      await tester.tap(find.byTooltip('Bình luận'));
      await tester.tap(find.byTooltip('Chia sẻ'));
      await tester.tap(find.byTooltip('Lưu bài'));
      expect(calls, ['thích', 'bình luận', 'chia sẻ', 'lưu']);
    });
  });

  testWidgets('SectionHeader có nút hoặc chú thích', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      Column(
        children: [
          SectionHeader(
            title: 'Nổi bật',
            actionLabel: 'Xem tất cả',
            onAction: () => taps++,
          ),
          const SectionHeader(title: 'Tất cả địa danh', caption: '15 địa danh'),
        ],
      ),
    );
    await tester.tap(find.text('Xem tất cả'));
    expect(taps, 1);
    expect(find.text('15 địa danh'), findsOneWidget);
  });

  testWidgets('AppFilterChip báo chọn và bỏ lọc', (tester) async {
    bool? selected;
    var deleted = false;
    await _pump(
      tester,
      Wrap(
        children: [
          AppFilterChip(
            label: 'Biển',
            selected: false,
            onSelected: (v) => selected = v,
          ),
          AppFilterChip(
            label: 'Lâm Đồng',
            selected: true,
            icon: Icons.location_city_outlined,
            onSelected: (_) {},
            onDeleted: () => deleted = true,
          ),
        ],
      ),
    );
    await tester.tap(find.text('Biển'));
    expect(selected, isTrue);
    await tester.tap(find.byTooltip('Bỏ lọc Lâm Đồng'));
    expect(deleted, isTrue);
  });

  group('AppButton', () {
    testWidgets('các kiểu đều bấm được và cao ít nhất 48', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        Column(
          children: [
            AppButton(
              label: 'Chỉ đường',
              icon: Icons.directions,
              onPressed: () => taps++,
            ),
            AppButton.tonal(label: 'Check-in', onPressed: () => taps++),
            AppButton.outlined(label: 'Huỷ', onPressed: () => taps++),
            AppButton(
              label: 'Đăng xuất',
              variant: AppButtonVariant.danger,
              onPressed: () => taps++,
            ),
          ],
        ),
      );
      for (final label in ['Chỉ đường', 'Check-in', 'Huỷ', 'Đăng xuất']) {
        await tester.tap(find.text(label));
        expect(
          tester
              .getSize(
                find.ancestor(
                  of: find.text(label),
                  matching: find.bySubtype<ButtonStyleButton>(),
                ),
              )
              .height,
          greaterThanOrEqualTo(48),
        );
      }
      expect(taps, 4);
    });

    testWidgets('đang xử lý thì khoá nút và hiện vòng xoay', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        AppButton(label: 'Lưu', loading: true, onPressed: () => taps++),
      );
      await tester.tap(find.text('Lưu'));
      expect(taps, 0);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('expand giãn hết chiều ngang', (tester) async {
      await _pump(
        tester,
        AppButton(label: 'Đăng nhập', expand: true, onPressed: () {}),
      );
      expect(tester.getSize(find.byType(FilledButton)).width, 360 - 32);
    });
  });

  testWidgets('AppTextField mật khẩu bấm mắt thì hiện chữ, có lỗi máy chủ', (
    tester,
  ) async {
    await _pump(
      tester,
      const AppTextField(
        label: 'Mật khẩu',
        icon: Icons.lock_outline,
        obscure: true,
        errorText: 'Email hoặc mật khẩu chưa đúng.',
      ),
    );
    expect(find.text('Mật khẩu'), findsOneWidget);
    expect(find.text('Email hoặc mật khẩu chưa đúng.'), findsOneWidget);
    EditableText editable() =>
        tester.widget<EditableText>(find.byType(EditableText));
    expect(editable().obscureText, isTrue);
    await tester.tap(find.byTooltip('Hiện mật khẩu'));
    await tester.pump();
    expect(editable().obscureText, isFalse);
  });

  testWidgets('EmptyState có nút hành động', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      EmptyState(
        icon: Icons.favorite_border_rounded,
        title: 'Chưa lưu địa danh nào',
        message: 'Bấm trái tim trên ảnh để lưu lại nơi muốn đến.',
        actionLabel: 'Khám phá ngay',
        onAction: () => taps++,
      ),
    );
    await tester.tap(find.text('Khám phá ngay'));
    expect(taps, 1);
  });

  testWidgets('ErrorBanner có nút Thử lại', (tester) async {
    var retries = 0;
    await _pump(
      tester,
      Column(
        children: [
          ErrorBanner(
            message: 'Không tải được danh sách.',
            onRetry: () => retries++,
          ),
          const ErrorBanner(
            message: 'Bật GPS để xếp theo khoảng cách.',
            tone: BannerTone.warning,
          ),
        ],
      ),
    );
    await tester.tap(find.text('Thử lại'));
    expect(retries, 1);
    expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
  });

  testWidgets('Skeleton đứng yên khi tắt hiệu ứng', (tester) async {
    await _pump(tester, const PlaceCardSkeleton());
    expect(find.byType(SkeletonBox), findsNWidgets(3));
    await tester.pumpAndSettle();
  });

  testWidgets('StatTile và MenuTile', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      Column(
        children: [
          const StatTile(
            label: 'Người dùng',
            value: '128',
            icon: Icons.group_outlined,
            caption: '+3 tuần này',
            captionPositive: true,
          ),
          MenuGroup(
            title: 'Hoạt động',
            children: [
              MenuTile(
                icon: Icons.favorite_border,
                title: 'Địa danh yêu thích',
                count: 5,
                onTap: () => taps++,
              ),
              MenuTile(
                icon: Icons.logout,
                title: 'Đăng xuất',
                danger: true,
                onTap: () => taps++,
              ),
            ],
          ),
        ],
      ),
    );
    expect(find.text('128'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.byType(Divider), findsOneWidget);
    await tester.tap(find.text('Địa danh yêu thích'));
    await tester.tap(find.text('Đăng xuất'));
    expect(taps, 2);
  });

  test('UserAvatar lấy chữ cái đầu của tên cuối', () {
    expect(UserAvatar.initialOf('Nguyễn Văn Ánh'), 'Á');
    expect(UserAvatar.initialOf(''), '?');
  });

  testWidgets('chữ x2 trên màn 360dp không tràn', (tester) async {
    await _pump(
      tester,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PlaceCard(
            place: _place,
            onTap: () {},
            onToggleFavorite: () {},
            extraInfo: '12 km',
          ),
          Row(
            children: [
              FeaturedPlaceCard(place: _place, onTap: () {}, width: 250),
            ],
          ),
          PostTile(post: _post(), onTap: () {}),
          CommunityPostCard(
            post: _post(),
            commentCount: 12,
            onTap: () {},
            onLike: () {},
            onComment: () {},
            onBookmark: () {},
            onShare: () {},
            menu: IconButton(
              onPressed: () {},
              icon: const Icon(Icons.more_vert),
            ),
          ),
          SectionHeader(
            title: 'Lưu trú và ăn uống',
            actionLabel: 'Xem tất cả',
            onAction: () {},
          ),
          const AppTextField(
            label: 'Email',
            icon: Icons.mail_outline,
            hint: 'ban@vidu.vn',
          ),
          const EmptyState(
            icon: Icons.favorite,
            title: 'Chưa lưu địa danh nào',
            message: 'Bấm trái tim trên ảnh để lưu lại nơi muốn đến.',
          ),
          ErrorBanner(
            message: 'Không tải được danh sách. Kiểm tra mạng rồi thử lại.',
            onRetry: () {},
          ),
          const Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Địa danh',
                  value: '15',
                  icon: Icons.place_outlined,
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Bài viết',
                  value: '42',
                  icon: Icons.article_outlined,
                ),
              ),
            ],
          ),
          MenuGroup(
            children: [
              MenuTile(
                icon: Icons.bookmark_border,
                title: 'Bài viết đã lưu',
                subtitle: 'Cẩm nang và cộng đồng',
                count: 12,
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });
}
