import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../state.dart';

const _letters = [
  ['A', 'apple', '🍎', 'إي'],
  ['B', 'ball', '⚽', 'بي'],
  ['C', 'cat', '🐱', 'سي'],
  ['D', 'dog', '🐶', 'دي'],
  ['E', 'egg', '🥚', 'إي'],
  ['F', 'fish', '🐟', 'إف'],
  ['G', 'grapes', '🍇', 'جي'],
  ['H', 'house', '🏠', 'إيتش'],
  ['I', 'ice', '🧊', 'آي'],
  ['J', 'juice', '🧃', 'جاي'],
  ['K', 'key', '🔑', 'كاي'],
  ['L', 'lion', '🦁', 'إل'],
  ['M', 'moon', '🌙', 'إم'],
  ['N', 'nose', '👃', 'إن'],
  ['O', 'orange', '🍊', 'أو'],
  ['P', 'pen', '🖊️', 'بي'],
  ['Q', 'queen', '👸', 'كيو'],
  ['R', 'rain', '🌧️', 'آر'],
  ['S', 'sun', '☀️', 'إس'],
  ['T', 'tree', '🌳', 'تي'],
  ['U', 'umbrella', '☂️', 'يو'],
  ['V', 'van', '🚐', 'في'],
  ['W', 'water', '💧', 'دابل يو'],
  ['X', 'box', '📦', 'إكس'],
  ['Y', 'yellow', '🟡', 'واي'],
  ['Z', 'zebra', '🦓', 'زد'],
];

const _sounds = [
  ['th', 'think / this', 'ث أو ذ (اللسان بين الأسنان)'],
  ['sh', 'ship / fish', 'ش'],
  ['ch', 'chair / teacher', 'تش'],
  ['ph', 'phone / photo', 'ف'],
  ['ee', 'see / green', 'ي طويلة (إي)'],
  ['oo', 'moon / food', 'و طويلة (أو)'],
  ['ai', 'rain / wait', 'إي'],
  ['ow / ou', 'cow / house', 'آو'],
  ['ng', 'sing / long', 'نغ (أنفية)'],
  ['c', 'cat / city', 'ك قبل a,o,u وس قبل e,i,y'],
  ['g', 'go / gem', 'غ/ك قوية، وأحياناً ج قبل e,i'],
  ['silent e', 'make / home', 'الحرف e الأخير لا يُنطق ويطيل صوت العلة'],
];

class AlphabetPage extends ConsumerWidget {
  const AlphabetPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sp = ref.read(speechProvider);
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('الحروف والأصوات')),
      body: ListView(padding: const EdgeInsets.all(14), children: [
        const Text('اضغط على أي حرف لتسمع اسمه وكلمة تبدأ به. الصوت بطيء وواضح.',
            style: TextStyle(fontSize: 16)),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.95,
          children: [
            for (final l in _letters)
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => sp.speak('${l[0]}. ${l[1]}', rate: 0.28),
                child: Container(
                  decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(14)),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('${l[0]} ${l[0].toLowerCase()}',
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                    Text(l[2], style: const TextStyle(fontSize: 30)),
                    Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(l[1], style: const TextStyle(fontSize: 14))),
                    Text(l[3], style: const TextStyle(fontSize: 12)),
                  ]),
                ),
              ),
          ],
        ),
        const SizedBox(height: 22),
        Text('أصوات مهمة في الإنجليزية', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final s in _sounds)
          Card(
            elevation: 0,
            color: cs.surfaceContainerHighest,
            child: ListTile(
              leading: Text(s[0], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              title: Directionality(textDirection: TextDirection.ltr, child: Text(s[1])),
              subtitle: Text(s[2]),
              trailing: const Icon(Icons.volume_up_rounded),
              onTap: () {
                final words = s[1].split(' / ');
                sp.speak(words.join('. '), rate: 0.25);
              },
            ),
          ),
        const SizedBox(height: 12),
        const Text(
            'نصيحة: الإنجليزية لا تُكتب كما تُنطق دائماً. اسمع الكلمة قبل أن تحفظ إملاءها، وكرّر بصوت عالٍ.'),
      ]),
    );
  }
}
