import 'package:flutter_test/flutter_test.dart';
import 'package:ibanking/base/api/services/vtuagent_service.dart';

void main() {
  test('uses explicit provider validity and infers common plan durations', () {
    expect(VtuDataPlan.resolveValidity('4GB 2-Day Plan', ''), '2 Days');
    expect(VtuDataPlan.resolveValidity('Awoof 750MB 1Day', null), '1 Day');
    expect(
        VtuDataPlan.resolveValidity('Silver Monthly Unlimited', ''), 'Monthly');
    expect(VtuDataPlan.resolveValidity('MTN 1GB Weekly', 'Weekly'), 'Weekly');
  });
}
