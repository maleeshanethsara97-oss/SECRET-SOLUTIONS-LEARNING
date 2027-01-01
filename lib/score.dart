int score(List questions, Map<int, int> picked) {
  var ok = 0;
  for (var i = 0; i < questions.length; i++) {
    if (picked[i] == questions[i]['a']) ok++;
  }
  return (ok * 100 / questions.length).round();
}
