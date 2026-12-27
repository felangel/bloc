# 0.3.2

- refactor(deps): migrate to Dart 3
- refactor(deps): upgrade minimum Dart SDK version to 3.14

# 0.3.1

- fix: trim history if needed when `limit` is changed ([#4902](https://github.com/felangel/bloc/pull/4902))
- fix: report lifecycle updates to the observer the bloc was created with ([#4962](https://github.com/felangel/bloc/pull/4962))
- fix: skip recording states that are not emitted ([#4954](https://github.com/felangel/bloc/pull/4954))
- refactor: various dependency updates
- chore: update copyright year
- chore: update build status badge
- chore: update sponsors

# 0.3.0

- refactor: upgrade to `bloc ^9.0.0` ([#4137](https://github.com/felangel/bloc/pull/4137))
- chore: add `funding` to `pubspec.yaml` ([#4200](https://github.com/felangel/bloc/pull/4200))
- chore: update sponsors

# 0.2.7

- refactor: use additional lint rules ([#4083](https://github.com/felangel/bloc/pull/4083))
- chore: update copyright year
- chore: update sponsors

# 0.2.6

- chore: update sponsors ([#4054](https://github.com/felangel/bloc/pull/4054))

# 0.2.5

- docs: fix inline doc comment macro ([#4007](https://github.com/felangel/bloc/pull/4007))
- chore: add `topics` to `pubspec.yaml` ([#3914](https://github.com/felangel/bloc/pull/3914))

# 0.2.4

- docs: upgrade to Dart 3 ([#3825](https://github.com/felangel/bloc/pull/3825))
- refactor: standardize analysis_options ([#3825](https://github.com/felangel/bloc/pull/3825))
- chore: update sdk constraints and fix analysis warnings ([#3825](https://github.com/felangel/bloc/pull/3825))

# 0.2.3

- chore: add screenshots to pubspec.yaml ([#3728](https://github.com/felangel/bloc/pull/3728))
- chore: update example to Dart 2.19 ([#3727](https://github.com/felangel/bloc/pull/3727))
- chore: upgrade to `bloc ^8.1.1` ([#3726](https://github.com/felangel/bloc/pull/3726))
- refactor: upgrade to Dart 2.19 ([#3699](https://github.com/felangel/bloc/pull/3699))
  - remove deprecated `invariant_booleans` lint rule

# 0.2.2

- chore: upgrade to `bloc v8.1.0`

# 0.2.1

- chore: upgrade to `bloc v8.0.1`

# 0.2.0

- **BREAKING**: feat: upgrade to `bloc v8.0.0`

# 0.2.0-dev.3

- **BREAKING**: feat: upgrade to `bloc v8.0.0-dev.5`

# 0.2.0-dev.2

- **BREAKING**: feat: upgrade to `bloc v8.0.0-dev.3`

# 0.2.0-dev.1

- **BREAKING**: feat: upgrade to `bloc v8.0.0-dev.2`

# 0.1.0

- feat: upgrade to `bloc ^7.2.0`

# 0.0.2

- feat: add support for conditional replays via `shouldReplay`

# 0.0.1

- **BREAKING**: opt into null safety
  - feat!: upgrade Dart SDK constraints to `>=2.12.0-0 <3.0.0`
  - feat!: upgrade to `bloc ^7.0.0`
  - chore: upgrade example to support sound null safety

# 0.0.1-nullsafety.3

- chore: upgrade to `bloc ^7.0.0-nullsafety.4`

# 0.0.1-nullsafety.2

- chore: upgrade to `bloc ^7.0.0-nullsafety.3`

# 0.0.1-nullsafety.1

- chore: upgrade to `bloc ^7.0.0-nullsafety.2`

# 0.0.1-nullsafety.0

- **BREAKING**: opt into null safety
  - feat!: upgrade Dart SDK constraints to `>=2.12.0-0 <3.0.0`
- **BREAKING**: refactor: upgrade to `bloc ^7.0.0-nullsafety.1`
- chore: upgrade example to support sound null safety
- docs: minor updates to README

# 0.0.1-dev.4

- feat: export `package:bloc/bloc.dart`
- deps: update to `bloc: ^6.1.0`
- deps: require `dart >=2.6.0`

# 0.0.1-dev.3

- docs: add inline documentation to mixins

# 0.0.1-dev.2

- **BREAKING**: `ReplayMixin` renamed to `ReplayCubitMixin`
- feat: `ReplayBloc` and `ReplayBlocMixin` support

# 0.0.1-dev.1

- feat: `ReplayCubit` and `ReplayMixin` dev release
