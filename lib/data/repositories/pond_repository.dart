import 'package:nuoitrongthuysan/core/constants/app_constants.dart';
import 'package:nuoitrongthuysan/domain/entities/pond.dart';

class PondRepository {
  List<Pond> getPonds() {
    return AppConstants.ponds.map((id) {
      return Pond(
        id: id,
        label: AppConstants.pondLabels[id] ?? id,
      );
    }).toList();
  }
}