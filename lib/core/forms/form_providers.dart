import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'form_definition.dart';

const visitFormAsset = 'assets/forms/visit_form_v1.json';
const labFormAsset = 'assets/forms/lab_form_v1.json';

final visitFormProvider = FutureProvider<FormDefinition>(
  (ref) async => FormDefinition.parse(await rootBundle.loadString(visitFormAsset)),
);

final labFormProvider = FutureProvider<FormDefinition>(
  (ref) async => FormDefinition.parse(await rootBundle.loadString(labFormAsset)),
);
