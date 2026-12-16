import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lueur/features/luna/data/models/luna_models.dart';
import 'package:lueur/features/luna/domain/entities/luna_entities.dart';
import 'package:lueur/features/luna/domain/repositories/luna_repository.dart';
import 'package:lueur/features/luna/domain/usecases/luna_usecases.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_cubits.dart';
import 'package:mocktail/mocktail.dart';

class _MockLunaRepository extends Mock implements LunaRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(const ActivityFeedbackInput(activity: ''));
  });

  test('cada 👍/👎 de la dosis manda la categoría de humor del video',
      () async {
    final repo = _MockLunaRepository();
    when(() => repo.sendFeedback(any()))
        .thenAnswer((_) async => const Right(unit));
    final cubit = DoseCubit(SendActivityFeedbackUseCase(repo));

    await cubit.rate(
      activity: 'dosis-risa',
      liked: true,
      label: 'animales',
      variant: 'animales',
    );

    final sent = verify(() => repo.sendFeedback(captureAny())).captured.single
        as ActivityFeedbackInput;
    expect(sent.activity, 'dosis-risa');
    expect(sent.variant, 'animales');
    expect(sent.need, 'laugh');
    expect(sent.liked, isTrue);
    expect(cubit.state.learned, contains('animales'));
    await cubit.close();
  });

  test('el cuerpo del feedback incluye variant solo si hay categoría', () {
    final withCategory = LunaModels.feedback(
      const ActivityFeedbackInput(
        activity: 'dosis-risa',
        variant: 'fails',
        liked: false,
      ),
    );
    expect(withCategory['activity'], 'dosis-risa');
    expect(withCategory['variant'], 'fails');
    expect(withCategory['liked'], isFalse);

    final plain = LunaModels.feedback(
      const ActivityFeedbackInput(activity: 'respiracion-478', hide: true),
    );
    expect(plain.containsKey('variant'), isFalse);
  });
}
