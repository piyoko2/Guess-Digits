import 'dart:math';
import 'dart:io';
import 'dart:core';

void main(){
// get the computer's guess
// var pcGuess = <int>[1, 2, 3, 4]; (for testing)
var fromlistnum = [];
var pcGuess = <int>[0, 0, 0, 0];
final dispchex = <List<bool>>[];


do{
pcGuess[0] = Random().nextInt(10);
} while (pcGuess[0] == 0);

print('pcguess  ${pcGuess}');
do {
pcGuess[1] = Random().nextInt(10);
} while (pcGuess[1] == pcGuess[0]);
print('pcguess  ${pcGuess}');
do{
pcGuess[2] = Random().nextInt(10);
} while (pcGuess[2] == pcGuess[1] || pcGuess[2] == pcGuess[0]);
print('pcguess  ${pcGuess}');
do{
pcGuess[3] = Random().nextInt(10);
} while (pcGuess[3] == pcGuess[1] || pcGuess[3] == pcGuess[0] || pcGuess[3] == pcGuess[2]);
print('pcguess  ${pcGuess}');

// end getting computer's guess
// start getting user's 8 guesses

outer:
for (var ix = 0; ix < 7; ix++) {
//print('i = $ix');
final dispchexrow = <bool>[];
// get user's first guess
final items = <int>[];

//
int n = 4;

const maxDigits = 4;

stdout.write("Enter your guess (max $maxDigits digits): ");
// get the raw string from the user
String raw = stdin.readLineSync() ?? '';


//var digitset = <int>[0, 1, 2, 3, 4, 5, 6, 7, 8, 9];
int? inputq = int.tryParse(raw);

if (raw.isEmpty || raw[0] == '0' || raw[0] == '-' || raw.length != maxDigits|| raw.contains( ",") || raw[0] == raw[1] || raw[0] == raw[2] || raw[0] == raw[3] || raw[1] == raw[2] || raw[1] == raw[3] || raw[2] == raw[3] || inputq == null) {
print("Retry. Only four digits, first digit can't be zero, and no duplicate digits.");
ix--;
continue;
} // closes if (raw.isEmpty]
//!digitset.contains raw[k] 


var listnum = raw.split('').map(int.tryParse).whereType<int>().toList();
var hits = 0 ;
var total = 0 ;

// compare listnum with pcGuess
for (var k = 0; k < 4; k++) {

if (listnum[k] == pcGuess[k]){
hits ++ ;
dispchexrow.add(true);
} else {
dispchexrow.add(false);
}//closes if listnum =  pcguess/else statement
if (pcGuess.contains(listnum[k])){
total ++ ;
} //closes if pcguess contains listnum


}//closes for loop k (testing user's guess)
dispchex.add(dispchexrow);


if (hits == maxDigits && total == maxDigits){
print('You win!');
break outer;

}
print('listnum ${listnum}');
//print('raw ${raw}');
//print('pcGuess ${pcGuess}');
//print('input ${input}');
//print('items ${items}');
print('hits ${hits}');
print('total ${total}');
//}
//

fromlistnum.add(listnum);
print('fromlistnum ${fromlistnum}');

print('dispchexrow ${dispchexrow}');
print('dispchex ${dispchex}');
}//closes for loop i (getting 8 guesses)

print('Sorry, you did not guess the correct digits: ${pcGuess[0]} ${pcGuess[1]} ${pcGuess[2]} ${pcGuess[3]}');
}// closes void main




