class SportTeam {
  final String id;
  final String name;
  final String zone;
  const SportTeam({required this.id, required this.name, required this.zone});
}

class SportStanding {
  final SportTeam team;
  final int w;
  final int l;
  final int pts;
  const SportStanding({
    required this.team,
    required this.w,
    required this.l,
    required this.pts,
  });
}

class SportGame {
  final SportTeam a;
  final SportTeam b;
  final int sa;
  final int sb;
  final String winner;
  final String? round;
  const SportGame({
    required this.a,
    required this.b,
    required this.sa,
    required this.sb,
    required this.winner,
    this.round,
  });
}

class SportGroup {
  final String letter;
  final List<SportTeam> teams;
  final List<SportStanding> standings;
  final List<SportGame> games;
  const SportGroup({
    required this.letter,
    required this.teams,
    required this.standings,
    required this.games,
  });
}

class SportArchive {
  final List<SportGroup> groups;
  final List<SportGame> qf;
  final List<SportGame> sf;
  final SportGame finalMatch;
  final SportGame bronze;
  final SportTeam champion;
  const SportArchive({
    required this.groups,
    required this.qf,
    required this.sf,
    required this.finalMatch,
    required this.bronze,
    required this.champion,
  });
}

const sportTeamNames = [
  'Тэнгэрийн шонхор',
  'Замын одод',
  'Алтан гүүр',
  'Их хурд',
  'Хөх асфальт',
  'Туулын хүч',
  'Өргөн зам',
  'Мөнгөн сум',
  'Шинэ гарц',
  'Наран баг',
  'Уулын оргил',
  'Хурдны шугам',
];

SportArchive sportDemo(String kind) {
  const shiftMap = {
    'billiards': 2,
    'darts': 4,
    'basketball': 0,
    'volleyball': 6,
  };
  final shift = shiftMap[kind] ?? 0;
  final names = [
    ...sportTeamNames.sublist(shift),
    ...sportTeamNames.sublist(0, shift),
  ];
  const letters = ['A', 'B', 'C', 'D'];
  final groups = <SportGroup>[];
  for (var g = 0; g < 4; g++) {
    final letter = letters[g];
    final teams = [
      for (var i = 0; i < 3; i++)
        SportTeam(id: '$letter${i + 1}', name: names[g * 3 + i], zone: letter),
    ];
    final scores = kind == 'basketball'
        ? [
            [78, 63],
            [85, 71],
            [72, 62],
          ]
        : kind == 'volleyball'
        ? [
            [3, 1],
            [3, 0],
            [3, 2],
          ]
        : kind == 'billiards'
        ? [
            [7, 4],
            [7, 5],
            [7, 6],
          ]
        : [
            [5, 2],
            [5, 3],
            [5, 4],
          ];
    const pairs = [
      [0, 1],
      [0, 2],
      [1, 2],
    ];
    final games = [
      for (var i = 0; i < pairs.length; i++)
        SportGame(
          a: teams[pairs[i][0]],
          b: teams[pairs[i][1]],
          sa: scores[i][0] + (kind == 'basketball' ? g * 2 : 0),
          sb: scores[i][1] + (kind == 'basketball' ? g * 2 : 0),
          winner: teams[pairs[i][0]].id,
        ),
    ];
    final standings = [
      for (final t in teams)
        SportStanding(
          team: t,
          w: games.where((m) => m.winner == t.id).length,
          l: games
              .where(
                (m) => (m.a.id == t.id || m.b.id == t.id) && m.winner != t.id,
              )
              .length,
          pts: games.where((m) => m.winner == t.id).length * 3,
        ),
    ]..sort((a, b) => b.pts.compareTo(a.pts));
    groups.add(
      SportGroup(
        letter: letter,
        teams: teams,
        standings: standings,
        games: games,
      ),
    );
  }

  final A = groups[0].standings.map((x) => x.team).toList();
  final B = groups[1].standings.map((x) => x.team).toList();
  final C = groups[2].standings.map((x) => x.team).toList();
  final D = groups[3].standings.map((x) => x.team).toList();

  SportGame mk(SportTeam a, SportTeam b, String round, int i) {
    final sa = kind == 'basketball'
        ? [84, 76, 88, 81, 92, 78, 86, 75][i]
        : kind == 'volleyball'
        ? [3, 3, 3, 3, 3, 2, 3, 3][i]
        : kind == 'billiards'
        ? [7, 5, 7, 7, 7, 5, 7, 5][i]
        : [5, 4, 5, 5, 5, 4, 5, 4][i];
    final sb = kind == 'basketball'
        ? [73, 82, 69, 74, 86, 83, 79, 71][i]
        : kind == 'volleyball'
        ? [1, 2, 0, 2, 2, 3, 1, 2][i]
        : kind == 'billiards'
        ? [4, 7, 5, 3, 4, 7, 3, 7][i]
        : [2, 5, 2, 3, 2, 5, 3, 5][i];
    final home = sa > sb ? a : b;
    final visitor = sa > sb ? b : a;
    return SportGame(
      a: home,
      b: visitor,
      sa: sa > sb ? sa : sb,
      sb: sa > sb ? sb : sa,
      winner: home.id,
      round: round,
    );
  }

  final qf = [
    mk(A[0], B[1], '1/4', 0),
    mk(C[0], D[1], '1/4', 2),
    mk(B[0], A[1], '1/4', 3),
    mk(D[0], C[1], '1/4', 4),
  ];
  final sf = [mk(qf[0].a, qf[1].a, '1/2', 0), mk(qf[2].a, qf[3].a, '1/2', 2)];
  final finalMatch = mk(sf[0].a, sf[1].a, 'Финал', 6);
  final bronze = mk(sf[0].b, sf[1].b, 'III байр', 7);
  return SportArchive(
    groups: groups,
    qf: qf,
    sf: sf,
    finalMatch: finalMatch,
    bronze: bronze,
    champion: finalMatch.a,
  );
}

final sportResults = {
  for (final t in ['billiards', 'darts', 'basketball', 'volleyball'])
    t: sportDemo(t),
};
