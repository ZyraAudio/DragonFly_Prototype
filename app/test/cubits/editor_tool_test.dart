import 'dart:async';

import 'package:archive/archive.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/handlers/handler.dart';
import 'package:butterfly/models/viewport.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly/services/asset.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Controller extends Mock implements EditorController {}

class _Loaded extends Mock implements DocumentLoaded {}

class _RendererCubit extends Mock implements RendererCubit {}

class _Assets extends Mock implements AssetService {}

class _LoadedSuccess extends Mock implements DocumentLoadSuccess {}

class _Bloc extends Mock implements DocumentBloc {}

class _InputCubit extends Mock implements EditorInputCubit {}

class _SaveCubit extends Mock implements DocumentSaveCubit {}

void main() {
  test(
    'screen modifier preserves permanent tool and clears after stroke',
    () async {
      final controller = _Controller();
      final document = _LoadedSuccess();
      final bloc = _Bloc();
      final input = _InputCubit();
      final save = _SaveCubit();
      final renderer = _RendererCubit();
      final handler = PenHandler(PenTool());
      final tools = ToolCubit(ToolRuntimeState(handler: handler));
      addTearDown(tools.close);
      when(() => controller.isClosed).thenReturn(false);
      when(() => controller.isEditingText).thenReturn(false);
      when(() => controller.inputCubit).thenReturn(input);
      when(() => controller.saveCubit).thenReturn(save);
      when(() => controller.rendererCubit).thenReturn(renderer);
      when(() => save.state).thenReturn(const DocumentSaveState());
      when(() => input.state).thenReturn(const EditorInputState());
      when(() => bloc.state).thenReturn(document);
      when(() => bloc.isClosed).thenReturn(false);
      when(() => document.data).thenReturn(NoteData(Archive()));
      when(() => document.info).thenReturn(DocumentInfo());
      when(() => document.page).thenReturn(DocumentPage());
      when(() => document.currentArea).thenReturn(null);

      tools.beginScreenModifier(controller, bloc, ScreenModifierMode.pan);
      await tools.waitForScreenModifier();
      expect(tools.screenModifierActive, isTrue);
      expect(tools.getHandler(), isA<HandHandler>());
      expect(tools.getHandler(disableTemporary: true), same(handler));
      tools.resetDownHandler(bloc, renderer);
      tools.resetReleaseHandler(bloc, renderer);
      expect(tools.screenModifierActive, isTrue);

      when(() => input.state).thenReturn(const EditorInputState(pointers: [1]));
      tools.releaseScreenModifier(controller, bloc);
      expect(tools.state.temporaryState, TemporaryState.removeAfterRelease);
      expect(tools.screenModifierActive, isTrue);
      when(() => input.state).thenReturn(const EditorInputState());
      tools.resetReleaseHandler(bloc, renderer);
      expect(tools.screenModifierActive, isFalse);
      expect(tools.getHandler(), same(handler));

      tools.beginScreenModifier(controller, bloc, ScreenModifierMode.pan);
      final activation = tools.waitForScreenModifier();
      tools.releaseScreenModifier(controller, bloc);
      await activation;
      expect(tools.screenModifierActive, isFalse);
      expect(tools.getHandler(), same(handler));

      tools.beginScreenModifier(controller, bloc, ScreenModifierMode.pan);
      await tools.waitForScreenModifier();
      when(() => input.state).thenReturn(const EditorInputState(pointers: [2]));
      tools.releaseScreenModifier(controller, bloc, force: true);
      expect(tools.screenModifierActive, isFalse);
      expect(tools.getHandler(), same(handler));
    },
  );

  for (final delayed in [false, true]) {
    testWidgets(
      '${delayed ? 'frame-delayed' : 'immediate'} pen preview advances while a canvas bake is pending',
      (tester) async {
        final controller = _Controller();
        final loaded = _Loaded();
        final rendererCubit = _RendererCubit();
        final transform = TransformCubit(1);
        final handler = PenHandler(PenTool());
        final tools = ToolCubit(ToolRuntimeState(handler: handler));
        final bake = Completer<void>();
        Future<void> dispose() async {
          tools.foregroundRefreshRunner.dispose();
          tools.delayedForegroundRefreshRunner.dispose();
          bake.complete();
          await tester.pump();
          await tools.foregroundRefreshRunner.disposeAndWait();
          await tools.delayedForegroundRefreshRunner.disposeAndWait();
          tools.disposeAllForegrounds();
          await tools.close();
          await transform.close();
        }

        try {
          when(() => controller.isClosed).thenReturn(false);
          when(() => controller.rendererCubit).thenReturn(rendererCubit);
          when(() => controller.transformCubit).thenReturn(transform);
          when(() => loaded.data).thenReturn(NoteData(Archive()));
          when(() => loaded.page).thenReturn(DocumentPage());
          when(() => loaded.info).thenReturn(DocumentInfo());
          when(() => loaded.assetService).thenReturn(_Assets());
          when(() => loaded.currentArea).thenReturn(null);
          // A completed stroke has not reached the canvas cache yet.
          when(() => rendererCubit.state).thenReturn(
            RendererRuntimeState(
              cameraViewport: CameraViewport.unbaked(
                unbakedElements: [PenRenderer(PenElement(id: 'completed'))],
              ),
            ),
          );
          when(
            () => rendererCubit.rendererStateChangesAffectBaked(
              const {},
              const {},
            ),
          ).thenReturn(false);
          when(() => rendererCubit.delayedBake(controller, loaded))
              .thenAnswer((_) => bake.future);

          Future<void> refresh() => delayed
              ? tools.delayedRefreshForegrounds(controller, loaded)
              : tools.refreshForegrounds(controller, loaded);
          final interval = Duration(milliseconds: delayed ? 16 : 0);
          final stroke = PenElement(
            id: 'drawing',
            points: [PathPoint(0, 0), PathPoint(10, 0)],
          );
          handler.elements[1] = stroke;
          unawaited(refresh());
          await tester.pump(interval);
          expect(
            (tools.state.foregrounds.single.element as PenElement)
                .points
                .last
                .x,
            10,
          );
          expect(bake.isCompleted, isFalse);

          handler.elements[1] = stroke.copyWith(
            points: [...stroke.points, PathPoint(20, 0)],
          );
          unawaited(refresh());
          await tester.pump(interval);
          expect(
            (tools.state.foregrounds.single.element as PenElement)
                .points
                .last
                .x,
            20,
            reason:
                'Drawing must update before the canvas cache finishes baking',
          );
          expect(bake.isCompleted, isFalse);
        } finally {
          await dispose();
        }
      },
    );
  }
}
