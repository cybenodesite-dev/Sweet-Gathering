import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sweet_gathering/data/repository.dart';
import 'package:sweet_gathering/design/seasonal_theme.dart';
import 'package:sweet_gathering/main.dart';
import 'package:sweet_gathering/models/models.dart';
import 'package:sweet_gathering/state/app_state.dart';

void main() {
  testWidgets('shows Arabic login screen', (tester) async {
    final state = AppState(DemoRepository());
    await tester.pumpWidget(SweetGatheringApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('اللمة الحلوة'), findsOneWidget);
    expect(find.text('المتابعة باستخدام Google'), findsOneWidget);
    expect(find.text('تصفح كزائر'), findsOneWidget);
  });

  test('pending posts are hidden from approved feed', () async {
    final state = AppState(DemoRepository());
    await state.load();

    expect(state.pendingPosts, isNotEmpty);
    expect(
      state.approvedPosts.every((p) => p.status == PostStatus.approved),
      isTrue,
    );
  });

  test('admin approval publishes a pending post', () async {
    final state = AppState(DemoRepository());
    await state.load();
    final pending = state.pendingPosts.first;

    state.reviewPost(pending, true);

    expect(state.approvedPosts.any((p) => p.id == pending.id), isTrue);
  });

  test('seasonal modes resolve manually and automatically', () {
    expect(resolveSeason(SeasonalMode.ramadan), GatheringSeason.ramadan);
    expect(resolveSeason(SeasonalMode.eidFitr), GatheringSeason.eidFitr);
    expect(resolveSeason(SeasonalMode.eidAdha), GatheringSeason.eidAdha);
    expect(resolveSeason(SeasonalMode.normal), GatheringSeason.normal);
    // 2027-01-01 is outside Ramadan/Eid in the arithmetic Hijri calendar.
    expect(
      resolveSeason(SeasonalMode.auto, DateTime(2027, 1, 1)),
      GatheringSeason.normal,
    );
  });

  test('private profile hides posts from non-followers', () async {
    final state = AppState(DemoRepository());
    await state.load();
    state.switchDemoRole(UserRole.member);
    final privateUser = state.users.firstWhere((u) => u.isPrivate);
    expect(state.canViewProfile(privateUser), isFalse);
    expect(state.postsByAuthor(privateUser.id), isEmpty);
  });

  test('messages require a member and support read state', () async {
    final state = AppState(DemoRepository());
    await state.load();
    await state.signInDemo();
    final before = state.conversationWith('sara').messages.length;
    state.sendMessage('sara', 'رسالة اختبار');
    final conversation = state.conversationWith('sara');
    expect(conversation.messages.length, before + 1);
    expect(conversation.messages.last.status, MessageStatus.read);
    state.markConversationRead('sara');
    expect(state.conversationWith('sara').unread, 0);
  });

  testWidgets('bottom navigation labels are readable and switch tabs',
      (tester) async {
    final state = AppState(DemoRepository());
    await tester.pumpWidget(SweetGatheringApp(state: state));
    await tester.pumpAndSettle();
    await state.signInDemo();
    await tester.pumpAndSettle();

    final palette = GatheringPalette.ofSeason(GatheringSeason.normal);
    Text navLabel(String label) => tester.widget<Text>(find.text(label).last);

    // Regression: labels were cream (onHero) on the light nav surface.
    expect(navLabel('الرئيسية').style!.color, palette.primary);
    expect(navLabel('الألبومات').style!.color, palette.muted);
    expect(find.bySemanticsLabel('الألبومات'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('الألبومات'));
    await tester.pumpAndSettle();
    expect(navLabel('الألبومات').style!.color, palette.primary);
    expect(navLabel('الرئيسية').style!.color, palette.muted);
  });

  test('notification permission and profile privacy update', () async {
    final state = AppState(DemoRepository());
    await state.load();
    await state.signInDemo();
    state.requestNotificationPermission(granted: true);
    expect(state.notificationPermission, NotificationPermissionState.granted);
    expect(state.notificationsEnabled, isTrue);
    state.updateProfile(
      name: 'محمود',
      bio: 'نبذة جديدة',
      photoSeed: 2,
      isPrivate: true,
      socialLinks: const {'instagram': '@7oud3.js'},
    );
    expect(state.currentUser!.isPrivate, isTrue);
    expect(state.currentUser!.bio, 'نبذة جديدة');
  });
}
