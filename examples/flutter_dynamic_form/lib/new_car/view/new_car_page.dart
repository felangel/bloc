import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dynamic_form/new_car/new_car.dart';
import 'package:flutter_dynamic_form/new_car_repository.dart';
import 'package:material_ui/material_ui.dart';

class NewCarPage extends StatelessWidget {
  const NewCarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocProvider(
        create: (_) => NewCarBloc(
          newCarRepository: context.read<NewCarRepository>(),
        )..add(const NewCarFormLoaded()),
        child: const NewCarForm(),
      ),
    );
  }
}

class NewCarForm extends StatelessWidget {
  const NewCarForm({super.key});

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: Alignment(0, -3 / 4),
      child: Padding(
        padding: .all(8),
        child: Column(
          crossAxisAlignment: .stretch,
          mainAxisSize: .min,
          children: [
            _BrandDropdownButton(),
            _ModelDropdownButton(),
            _YearDropdownButton(),
            _FormSubmitButton(),
          ],
        ),
      ),
    );
  }
}

class _BrandDropdownButton extends StatelessWidget {
  const _BrandDropdownButton();

  @override
  Widget build(BuildContext context) {
    final (brands, brand) = context.select(
      (NewCarBloc bloc) => (bloc.state.brands, bloc.state.brand),
    );
    return Material(
      child: DropdownButton<String>(
        key: const Key('newCarForm_brand_dropdownButton'),
        items: brands.isNotEmpty
            ? [
                ...brands.map(
                  (brand) => DropdownMenuItem(
                    value: brand,
                    child: Text(brand),
                  ),
                ),
              ]
            : const [],
        value: brand,
        hint: const Text('Select a Brand'),
        onChanged: (brand) => context.read<NewCarBloc>().add(
          NewCarBrandChanged(brand: brand),
        ),
      ),
    );
  }
}

class _ModelDropdownButton extends StatelessWidget {
  const _ModelDropdownButton();

  @override
  Widget build(BuildContext context) {
    final (models, model) = context.select(
      (NewCarBloc bloc) => (bloc.state.models, bloc.state.model),
    );
    return Material(
      child: DropdownButton<String>(
        key: const Key('newCarForm_model_dropdownButton'),
        items: models.isNotEmpty
            ? [
                ...models.map(
                  (model) => DropdownMenuItem(value: model, child: Text(model)),
                ),
              ]
            : const [],
        value: model,
        hint: const Text('Select a Model'),
        onChanged: (model) => context.read<NewCarBloc>().add(
          NewCarModelChanged(model: model),
        ),
      ),
    );
  }
}

class _YearDropdownButton extends StatelessWidget {
  const _YearDropdownButton();

  @override
  Widget build(BuildContext context) {
    final (years, year) = context.select(
      (NewCarBloc bloc) => (bloc.state.years, bloc.state.year),
    );
    return Material(
      child: DropdownButton<String>(
        key: const Key('newCarForm_year_dropdownButton'),
        items: years.isNotEmpty
            ? [
                ...years.map(
                  (year) => DropdownMenuItem(value: year, child: Text(year)),
                ),
              ]
            : const [],
        value: year,
        hint: const Text('Select a Year'),
        onChanged: (year) => context.read<NewCarBloc>().add(
          NewCarYearChanged(year: year),
        ),
      ),
    );
  }
}

class _FormSubmitButton extends StatelessWidget {
  const _FormSubmitButton();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<NewCarBloc>().state;

    void onFormSubmitted() {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Submitted ${state.brand} ${state.model} ${state.year}',
            ),
          ),
        );
    }

    return ElevatedButton(
      onPressed: state.isComplete ? onFormSubmitted : null,
      child: const Text('Submit'),
    );
  }
}
