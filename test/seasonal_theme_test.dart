import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sweet_gathering/design/seasonal_theme.dart';
void main(){for(final season in GatheringSeason.values){testWidgets('season $season renders decoration',(tester)async{await tester.pumpWidget(MaterialApp(home:SeasonalBackdrop(palette:GatheringPalette.ofSeason(season),child:const Text('محتوى'))));expect(find.text('محتوى'),findsOneWidget);if(season!=GatheringSeason.normal)expect(find.byType(SeasonalDecoration),findsOneWidget);});}}
