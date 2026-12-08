import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';
import '../data/repositories/drug_repository.dart';
import '../data/repositories/pharmacy_repository.dart';
import '../data/repositories/availability_repository.dart';

final drugRepositoryProvider = Provider((ref) => DrugRepository(ref.watch(dioProvider)));
final pharmacyRepositoryProvider = Provider((ref) => PharmacyRepository(ref.watch(dioProvider)));
final availabilityRepositoryProvider = Provider((ref) => AvailabilityRepository(ref.watch(dioProvider)));
