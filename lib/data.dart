// Words and pictures of every section. Pictures are assets/images/<img>.webp

class Item {
  final String img, en, ur;
  // Urdu alphabet only: the line shown and read, such as "ا سے انار".
  final String full;
  const Item(this.img, this.en, this.ur, [this.full = '']);
}

class Letter {
  final String letter;
  final List<Item> words;
  const Letter(this.letter, this.words);
}

const englishLetters = <Letter>[
  Letter('A', [
    Item('red_apple', 'Apple', 'سیب'),
    Item('woman', 'Aunt', 'آنٹی'),
    Item('drawing_000', 'Apron', 'ایپرن'),
  ]),
  Letter('B', [
    Item('soccer_ball', 'Ball', 'گیند'),
    Item('banana', 'Banana', 'کیلا'),
    Item('bus', 'Bus', 'بس'),
  ]),
  Letter('C', [
    Item('cat', 'Cat', 'بلی'),
    Item('hot_beverage', 'Cup', 'کپ'),
    Item('automobile', 'Car', 'کار'),
  ]),
  Letter('D', [
    Item('dog', 'Dog', 'کتا'),
    Item('duck', 'Duck', 'بطخ'),
    Item('door', 'Door', 'دروازہ'),
  ]),
  Letter('E', [
    Item('egg', 'Egg', 'انڈا'),
    Item('elephant', 'Elephant', 'ہاتھی'),
    Item('eye', 'Eye', 'آنکھ'),
  ]),
  Letter('F', [
    Item('fish', 'Fish', 'مچھلی'),
    Item('frog', 'Frog', 'مینڈک'),
    Item('blossom', 'Flower', 'پھول'),
  ]),
  Letter('G', [
    Item('grapes', 'Grapes', 'انگور'),
    Item('goat', 'Goat', 'بکری'),
    Item('giraffe', 'Giraffe', 'زرافہ'),
  ]),
  Letter('H', [
    Item('house', 'House', 'گھر'),
    Item('chicken', 'Hen', 'مرغی'),
    Item('horse', 'Horse', 'گھوڑا'),
  ]),
  Letter('I', [
    Item('soft_ice_cream', 'Ice cream', 'آئس کریم'),
    Item('drawing_001', 'Igloo', 'برف کا گھر'),
    Item('drawing_002', 'Iron', 'استری'),
  ]),
  Letter('J', [
    Item('beverage_box', 'Juice', 'جوس'),
    Item('drawing_003', 'Jug', 'جگ'),
    Item('sport_utility_vehicle', 'Jeep', 'جیپ'),
  ]),
  Letter('K', [
    Item('kite', 'Kite', 'پتنگ'),
    Item('key', 'Key', 'چابی'),
    Item('kangaroo', 'Kangaroo', 'کینگرو'),
  ]),
  Letter('L', [
    Item('lion', 'Lion', 'شیر'),
    Item('lemon', 'Lemon', 'لیموں'),
    Item('locked', 'Lock', 'تالا'),
  ]),
  Letter('M', [
    Item('mango', 'Mango', 'آم'),
    Item('monkey', 'Monkey', 'بندر'),
    Item('crescent_moon', 'Moon', 'چاند'),
  ]),
  Letter('N', [
    Item('nose', 'Nose', 'ناک'),
    Item('nest_with_eggs', 'Nest', 'گھونسلا'),
    Item('goal_net', 'Net', 'جال'),
  ]),
  Letter('O', [
    Item('tangerine', 'Orange', 'مالٹا'),
    Item('owl', 'Owl', 'الو'),
    Item('onion', 'Onion', 'پیاز'),
  ]),
  Letter('P', [
    Item('parrot', 'Parrot', 'طوطا'),
    Item('peacock', 'Peacock', 'مور'),
    Item('fountain_pen', 'Pen', 'قلم'),
  ]),
  Letter('Q', [
    Item('person_with_crown', 'Queen', 'ملکہ'),
    Item('front_facing_baby_chick', 'Quail', 'بٹیر'),
    Item('drawing_004', 'Quilt', 'رضائی'),
  ]),
  Letter('R', [
    Item('rabbit', 'Rabbit', 'خرگوش'),
    Item('rose', 'Rose', 'گلاب'),
    Item('ring', 'Ring', 'انگوٹھی'),
  ]),
  Letter('S', [
    Item('sun_with_face', 'Sun', 'سورج'),
    Item('star', 'Star', 'ستارہ'),
    Item('ship', 'Ship', 'بحری جہاز'),
  ]),
  Letter('T', [
    Item('deciduous_tree', 'Tree', 'درخت'),
    Item('tiger', 'Tiger', 'باگھ'),
    Item('locomotive', 'Train', 'ریل گاڑی'),
  ]),
  Letter('U', [
    Item('umbrella', 'Umbrella', 'چھتری'),
    Item('man', 'Uncle', 'انکل'),
    Item('drawing_005', 'Unicycle', 'ایک پہیہ سائیکل'),
  ]),
  Letter('V', [
    Item('minibus', 'Van', 'وین'),
    Item('violin', 'Violin', 'وائلن'),
    Item('green_salad', 'Vegetables', 'سبزیاں'),
  ]),
  Letter('W', [
    Item('watch', 'Watch', 'گھڑی'),
    Item('watermelon', 'Watermelon', 'تربوز'),
    Item('wheel', 'Wheel', 'پہیہ'),
  ]),
  Letter('X', [
    Item('drawing_006', 'Xylophone', 'زائلوفون'),
    Item('x_ray', 'X-ray', 'ایکسرے'),
    Item('fox', 'Fox', 'لومڑی'),
  ]),
  Letter('Y', [
    Item('bison', 'Yak', 'یاک'),
    Item('sailboat', 'Yacht', 'کشتی'),
    Item('yellow_circle', 'Yellow', 'پیلا'),
  ]),
  Letter('Z', [
    Item('zebra', 'Zebra', 'زیبرا'),
    Item('drawing_007', 'Zoo', 'چڑیا گھر'),
    Item('keycap_0', 'Zero', 'صفر'),
  ]),
];

const urduLetters = <Letter>[
  Letter('آ', [
    Item('mango', '', 'آم', 'آ سے آم'),
    Item('potato', '', 'آلو', 'آ سے آلو'),
    Item('eye', '', 'آنکھ', 'آ سے آنکھ'),
  ]),
  Letter('ا', [
    Item('drawing_008', '', 'انار', 'ا سے انار'),
    Item('camel', '', 'اونٹ', 'ا سے اونٹ'),
    Item('egg', '', 'انڈا', 'ا سے انڈا'),
  ]),
  Letter('ب', [
    Item('cat', '', 'بلی', 'ب سے بلی'),
    Item('duck', '', 'بطخ', 'ب سے بطخ'),
    Item('goat', '', 'بکری', 'ب سے بکری'),
  ]),
  Letter('پ', [
    Item('snow_capped_mountain', '', 'پہاڑ', 'پ سے پہاڑ'),
    Item('kite', '', 'پتنگ', 'پ سے پتنگ'),
    Item('folding_hand_fan', '', 'پنکھا', 'پ سے پنکھا'),
  ]),
  Letter('ت', [
    Item('butterfly', '', 'تتلی', 'ت سے تتلی'),
    Item('watermelon', '', 'تربوز', 'ت سے تربوز'),
    Item('locked', '', 'تالا', 'ت سے تالا'),
  ]),
  Letter('ٹ', [
    Item('tomato', '', 'ٹماٹر', 'ٹ سے ٹماٹر'),
    Item('billed_cap', '', 'ٹوپی', 'ٹ سے ٹوپی'),
    Item('delivery_truck', '', 'ٹرک', 'ٹ سے ٹرک'),
  ]),
  Letter('ث', [
    Item('drawing_009', '', 'ثمر', 'ث سے ثمر'),
    Item('drawing_010', '', 'مثلث', 'مثلث میں ث'),
    Item('drawing_011', '', 'ثریا', 'ث سے ثریا'),
  ]),
  Letter('ج', [
    Item('airplane', '', 'جہاز', 'ج سے جہاز'),
    Item('mans_shoe', '', 'جوتا', 'ج سے جوتا'),
    Item('drawing_003', '', 'جگ', 'ج سے جگ'),
  ]),
  Letter('چ', [
    Item('crescent_moon', '', 'چاند', 'چ سے چاند'),
    Item('bird', '', 'چڑیا', 'چ سے چڑیا'),
    Item('key', '', 'چابی', 'چ سے چابی'),
  ]),
  Letter('ح', [
    Item('drawing_012', '', 'حویلی', 'ح سے حویلی'),
    Item('woman_with_headscarf', '', 'حجاب', 'ح سے حجاب'),
    Item('drawing_013', '', 'حاجی', 'ح سے حاجی'),
  ]),
  Letter('خ', [
    Item('rabbit', '', 'خرگوش', 'خ سے خرگوش'),
    Item('melon', '', 'خربوزہ', 'خ سے خربوزہ'),
    Item('drawing_014', '', 'خوبانی', 'خ سے خوبانی'),
  ]),
  Letter('د', [
    Item('door', '', 'دروازہ', 'د سے دروازہ'),
    Item('deciduous_tree', '', 'درخت', 'د سے درخت'),
    Item('glass_of_milk', '', 'دودھ', 'د سے دودھ'),
  ]),
  Letter('ڈ', [
    Item('bread', '', 'ڈبل روٹی', 'ڈ سے ڈبل روٹی'),
    Item('bucket', '', 'ڈول', 'ڈ سے ڈول'),
    Item('dolphin', '', 'ڈولفن', 'ڈ سے ڈولفن'),
  ]),
  Letter('ذ', [
    Item('sparkles', '', 'ذرہ', 'ذ سے ذرہ'),
    Item('student', '', 'ذہین', 'ذ سے ذہین'),
    Item('bento_box', '', 'ذائقہ', 'ذ سے ذائقہ'),
  ]),
  Letter('ر', [
    Item('locomotive', '', 'ریل', 'ر سے ریل'),
    Item('flatbread', '', 'روٹی', 'ر سے روٹی'),
    Item('bear', '', 'ریچھ', 'ر سے ریچھ'),
  ]),
  Letter('ڑ', [
    Item('horse', '', 'گھوڑا', 'گھوڑا میں ڑ'),
    Item('snow_capped_mountain', '', 'پہاڑ', 'پہاڑ میں ڑ'),
    Item('broom', '', 'جھاڑو', 'جھاڑو میں ڑ'),
  ]),
  Letter('ز', [
    Item('giraffe', '', 'زرافہ', 'ز سے زرافہ'),
    Item('zebra', '', 'زیبرا', 'ز سے زیبرا'),
    Item('chains', '', 'زنجیر', 'ز سے زنجیر'),
  ]),
  Letter('ژ', [
    Item('cloud_with_snow', '', 'ژالہ', 'ژ سے ژالہ'),
    Item('snake', '', 'اژدہا', 'اژدہا میں ژ'),
    Item('television', '', 'ٹیلی ویژن', 'ٹیلی ویژن میں ژ'),
  ]),
  Letter('س', [
    Item('red_apple', '', 'سیب', 'س سے سیب'),
    Item('sun_with_face', '', 'سورج', 'س سے سورج'),
    Item('bicycle', '', 'سائیکل', 'س سے سائیکل'),
  ]),
  Letter('ش', [
    Item('lion', '', 'شیر', 'ش سے شیر'),
    Item('drawing_015', '', 'شلجم', 'ش سے شلجم'),
    Item('honey_pot', '', 'شہد', 'ش سے شہد'),
  ]),
  Letter('ص', [
    Item('couch_and_lamp', '', 'صوفہ', 'ص سے صوفہ'),
    Item('amphora', '', 'صراحی', 'ص سے صراحی'),
    Item('keycap_0', '', 'صفر', 'ص سے صفر'),
  ]),
  Letter('ض', [
    Item('multiply', '', 'ضرب', 'ض سے ضرب'),
    Item('drawing_016', '', 'حوض', 'حوض میں ض'),
    Item('drawing_017', '', 'وضو', 'وضو میں ض'),
  ]),
  Letter('ط', [
    Item('parrot', '', 'طوطا', 'ط سے طوطا'),
    Item('drawing_018', '', 'طبلہ', 'ط سے طبلہ'),
    Item('airplane', '', 'طیارہ', 'ط سے طیارہ'),
  ]),
  Letter('ظ', [
    Item('mosque', '', 'ظہر', 'ظ سے ظہر'),
    Item('police_officer', '', 'محافظ', 'محافظ میں ظ'),
    Item('sunrise_over_mountains', '', 'منظر', 'منظر میں ظ'),
  ]),
  Letter('ع', [
    Item('glasses', '', 'عینک', 'ع سے عینک'),
    Item('eagle', '', 'عقاب', 'ع سے عقاب'),
    Item('lotion_bottle', '', 'عطر', 'ع سے عطر'),
  ]),
  Letter('غ', [
    Item('balloon', '', 'غبارہ', 'غ سے غبارہ'),
    Item('drawing_019', '', 'غار', 'غ سے غار'),
    Item('drawing_020', '', 'غالیچہ', 'غ سے غالیچہ'),
  ]),
  Letter('ف', [
    Item('dove', '', 'فاختہ', 'ف سے فاختہ'),
    Item('fountain', '', 'فوارہ', 'ف سے فوارہ'),
    Item('drawing_021', '', 'فانوس', 'ف سے فانوس'),
  ]),
  Letter('ق', [
    Item('fountain_pen', '', 'قلم', 'ق سے قلم'),
    Item('scissors', '', 'قینچی', 'ق سے قینچی'),
    Item('drawing_022', '', 'قمیض', 'ق سے قمیض'),
  ]),
  Letter('ک', [
    Item('blue_book', '', 'کتاب', 'ک سے کتاب'),
    Item('dog', '', 'کتا', 'ک سے کتا'),
    Item('chair', '', 'کرسی', 'ک سے کرسی'),
  ]),
  Letter('گ', [
    Item('cow', '', 'گائے', 'گ سے گائے'),
    Item('carrot', '', 'گاجر', 'گ سے گاجر'),
    Item('rose', '', 'گلاب', 'گ سے گلاب'),
  ]),
  Letter('ل', [
    Item('lemon', '', 'لیموں', 'ل سے لیموں'),
    Item('drawing_023', '', 'لڈو', 'ل سے لڈو'),
    Item('drawing_024', '', 'لٹو', 'ل سے لٹو'),
  ]),
  Letter('م', [
    Item('fish', '', 'مچھلی', 'م سے مچھلی'),
    Item('peacock', '', 'مور', 'م سے مور'),
    Item('chicken', '', 'مرغی', 'م سے مرغی'),
  ]),
  Letter('ن', [
    Item('coconut', '', 'ناریل', 'ن سے ناریل'),
    Item('canoe', '', 'ناؤ', 'ن سے ناؤ'),
    Item('nose', '', 'ناک', 'ن سے ناک'),
  ]),
  Letter('و', [
    Item('page_facing_up', '', 'ورق', 'و سے ورق'),
    Item('minibus', '', 'وین', 'و سے وین'),
    Item('whale', '', 'وہیل', 'و سے وہیل'),
  ]),
  Letter('ہ', [
    Item('elephant', '', 'ہاتھی', 'ہ سے ہاتھی'),
    Item('deer', '', 'ہرن', 'ہ سے ہرن'),
    Item('airplane', '', 'ہوائی جہاز', 'ہ سے ہوائی جہاز'),
  ]),
  Letter('ھ', [
    Item('mantelpiece_clock', '', 'گھڑی', 'گھڑی میں ھ'),
    Item('house', '', 'گھر', 'گھر میں ھ'),
    Item('blossom', '', 'پھول', 'پھول میں ھ'),
  ]),
  Letter('ء', [
    Item('studio_microphone', '', 'مائیک', 'مائیک میں ء'),
    Item('teapot', '', 'چائے', 'چائے میں ء'),
    Item('cow', '', 'گائے', 'گائے میں ء'),
  ]),
  Letter('ی', [
    Item('yo_yo', '', 'یویو', 'ی سے یویو'),
    Item('ice', '', 'یخ', 'ی سے یخ'),
    Item('gem_stone', '', 'یاقوت', 'ی سے یاقوت'),
  ]),
  Letter('ے', [
    Item('banana', '', 'کیلے', 'کیلے میں ے'),
    Item('egg', '', 'انڈے', 'انڈے میں ے'),
    Item('star', '', 'تارے', 'تارے میں ے'),
  ]),
];

const shapeItems = <Item>[
  Item('drawing_025', 'Circle', 'دائرہ'),
  Item('drawing_026', 'Square', 'مربع'),
  Item('drawing_027', 'Triangle', 'مثلث'),
];

const colorItems = <Item>[
  Item('drawing_028', 'Red', 'لال'),
  Item('drawing_029', 'Blue', 'نیلا'),
  Item('drawing_030', 'Yellow', 'پیلا'),
  Item('drawing_031', 'Green', 'سبز'),
  Item('drawing_032', 'Orange', 'نارنجی'),
  Item('drawing_033', 'Purple', 'جامنی'),
  Item('drawing_034', 'Pink', 'گلابی'),
  Item('drawing_035', 'Black', 'کالا'),
  Item('drawing_036', 'White', 'سفید'),
];

const familyItems = <Item>[
  Item('woman_with_headscarf', 'Mother', 'امی'),
  Item('man_beard', 'Father', 'ابو'),
  Item('girl', 'Sister', 'بہن'),
  Item('boy', 'Brother', 'بھائی'),
  Item('old_woman', 'Grandmother', 'دادی'),
  Item('old_man', 'Grandfather', 'دادا'),
];

const flowerItems = <Item>[
  Item('rose', 'Rose', 'گلاب'),
  Item('sunflower', 'Sunflower', 'سورج مکھی'),
  Item('lotus', 'Lotus', 'کنول'),
  Item('drawing_037', 'Marigold', 'گیندا'),
  Item('tulip', 'Tulip', 'ٹیولپ'),
  Item('drawing_038', 'Jasmine', 'چنبیلی'),
];

const fruitItems = <Item>[
  Item('red_apple', 'Apple', 'سیب'),
  Item('banana', 'Banana', 'کیلا'),
  Item('tangerine', 'Orange', 'مالٹا'),
  Item('grapes', 'Grapes', 'انگور'),
  Item('mango', 'Mango', 'آم'),
  Item('watermelon', 'Watermelon', 'تربوز'),
  Item('melon', 'Melon', 'خربوزہ'),
  Item('strawberry', 'Strawberry', 'سٹرابیری'),
  Item('drawing_039', 'Guava', 'امرود'),
  Item('drawing_008', 'Pomegranate', 'انار'),
  Item('drawing_040', 'Papaya', 'پپیتا'),
  Item('pineapple', 'Pineapple', 'انناس'),
  Item('peach', 'Peach', 'آڑو'),
  Item('cherries', 'Cherry', 'چیری'),
  Item('pear', 'Pear', 'ناشپاتی'),
  Item('lemon', 'Lemon', 'لیموں'),
  Item('coconut', 'Coconut', 'ناریل'),
];

const vegetableItems = <Item>[
  Item('carrot', 'Carrot', 'گاجر'),
  Item('potato', 'Potato', 'آلو'),
  Item('tomato', 'Tomato', 'ٹماٹر'),
  Item('cucumber', 'Cucumber', 'کھیرا'),
  Item('onion', 'Onion', 'پیاز'),
  Item('eggplant', 'Brinjal', 'بینگن'),
  Item('drawing_041', 'Cauliflower', 'پھول گوبھی'),
  Item('drawing_042', 'Cabbage', 'بند گوبھی'),
  Item('pea_pod', 'Peas', 'مٹر'),
  Item('leafy_green', 'Spinach', 'پالک'),
  Item('drawing_043', 'Okra', 'بھنڈی'),
  Item('drawing_044', 'Pumpkin', 'کدو'),
  Item('drawing_045', 'Radish', 'مولی'),
  Item('bell_pepper', 'Capsicum', 'شملہ مرچ'),
  Item('garlic', 'Garlic', 'لہسن'),
  Item('drawing_015', 'Turnip', 'شلجم'),
];

const petItems = <Item>[
  Item('cat', 'Cat', 'بلی'),
  Item('dog', 'Dog', 'کتا'),
  Item('rabbit', 'Rabbit', 'خرگوش'),
  Item('parrot', 'Parrot', 'طوطا'),
  Item('dove', 'Pigeon', 'کبوتر'),
  Item('bird', 'Bird', 'پرندہ'),
  Item('chicken', 'Hen', 'مرغی'),
  Item('duck', 'Duck', 'بطخ'),
  Item('goat', 'Goat', 'بکری'),
  Item('ewe', 'Sheep', 'بھیڑ'),
  Item('cow', 'Cow', 'گائے'),
  Item('water_buffalo', 'Buffalo', 'بھینس'),
  Item('horse', 'Horse', 'گھوڑا'),
  Item('donkey', 'Donkey', 'گدھا'),
  Item('camel', 'Camel', 'اونٹ'),
  Item('fish', 'Fish', 'مچھلی'),
];

const wildItems = <Item>[
  Item('lion', 'Lion', 'شیر'),
  Item('tiger', 'Tiger', 'باگھ'),
  Item('elephant', 'Elephant', 'ہاتھی'),
  Item('giraffe', 'Giraffe', 'زرافہ'),
  Item('zebra', 'Zebra', 'زیبرا'),
  Item('bear', 'Bear', 'ریچھ'),
  Item('monkey', 'Monkey', 'بندر'),
  Item('wolf', 'Wolf', 'بھیڑیا'),
  Item('fox', 'Fox', 'لومڑی'),
  Item('deer', 'Deer', 'ہرن'),
  Item('crocodile', 'Crocodile', 'مگرمچھ'),
  Item('snake', 'Snake', 'سانپ'),
  Item('panda', 'Panda', 'پانڈا'),
  Item('kangaroo', 'Kangaroo', 'کینگرو'),
  Item('peacock', 'Peacock', 'مور'),
];

const applePicture = 'red_apple';

// English and Urdu names of the numbers 1 to 20.
const numberNames = <List<String>>[
  ['One', 'ایک'],
  ['Two', 'دو'],
  ['Three', 'تین'],
  ['Four', 'چار'],
  ['Five', 'پانچ'],
  ['Six', 'چھ'],
  ['Seven', 'سات'],
  ['Eight', 'آٹھ'],
  ['Nine', 'نو'],
  ['Ten', 'دس'],
  ['Eleven', 'گیارہ'],
  ['Twelve', 'بارہ'],
  ['Thirteen', 'تیرہ'],
  ['Fourteen', 'چودہ'],
  ['Fifteen', 'پندرہ'],
  ['Sixteen', 'سولہ'],
  ['Seventeen', 'سترہ'],
  ['Eighteen', 'اٹھارہ'],
  ['Nineteen', 'انیس'],
  ['Twenty', 'بیس'],
];

// Body parts: id, English, Urdu.
const bodyParts = <List<String>>[
  ['hair', 'Hair', 'بال'],
  ['head', 'Head', 'سر'],
  ['eye', 'Eye', 'آنکھ'],
  ['ear', 'Ear', 'کان'],
  ['nose', 'Nose', 'ناک'],
  ['mouth', 'Mouth', 'منہ'],
  ['tummy', 'Tummy', 'پیٹ'],
  ['arm', 'Arm', 'بازو'],
  ['hand', 'Hand', 'ہاتھ'],
  ['leg', 'Leg', 'ٹانگ'],
  ['foot', 'Foot', 'پاؤں'],
];
