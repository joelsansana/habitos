import 'moveable_feasts.dart';

class CatholicFeast {
  final String name;
  final int month;
  final int day;
  final bool isHolyDayOfObligation;
  final bool isFullAbstinence;
  final bool isPartialAbstinence;
  final bool isFastingDay;

  const CatholicFeast({
    required this.name,
    required this.month,
    required this.day,
    this.isHolyDayOfObligation = false,
    this.isFullAbstinence = false,
    this.isPartialAbstinence = false,
    this.isFastingDay = false,
  });
}

class CatholicFeasts {
  static const List<CatholicFeast> feasts = [
    // January
    CatholicFeast(name: 'Circuncisão do Senhor', month: 1, day: 1, isHolyDayOfObligation: true),
    CatholicFeast(name: 'Octavo dia de São Estêvão, Primeiro Mártir', month: 1, day: 2, isFullAbstinence: true),
    CatholicFeast(name: 'Octavo dia de São Estêvão, Primeiro Mártir', month: 1, day: 3),
    CatholicFeast(name: 'Santíssimo Nome de Jesus', month: 1, day: 4),
    CatholicFeast(name: 'Santo Telesforo, Papa e Mártir', month: 1, day: 5),
    CatholicFeast(name: 'Epifania do Senhor', month: 1, day: 6, isHolyDayOfObligation: true),
    CatholicFeast(name: 'Octava da Epifania', month: 1, day: 7),
    CatholicFeast(name: 'Octava da Epifania', month: 1, day: 8),
    CatholicFeast(name: 'Octava da Epifania', month: 1, day: 9, isFullAbstinence: true),
    CatholicFeast(name: 'Octava da Epifania', month: 1, day: 10),
    CatholicFeast(name: 'Sagrada Família de Jesus, Maria e José', month: 1, day: 11),
    CatholicFeast(name: 'São Higino, Papa e Mártir', month: 1, day: 12),
    CatholicFeast(name: 'Octava da Epifania', month: 1, day: 13),
    CatholicFeast(name: 'São Hilário, Bispo', month: 1, day: 14),
    CatholicFeast(name: 'São Paulo Eremita, Confessor', month: 1, day: 15),
    CatholicFeast(name: 'São Marcelo I, Papa e Mártir', month: 1, day: 16, isFullAbstinence: true),
    CatholicFeast(name: 'Santo António, Abade', month: 1, day: 17),
    CatholicFeast(name: 'Cátedra de São Pedro em Roma', month: 1, day: 18),
    CatholicFeast(name: 'SS. Mário, Marta, Audifax e Abacum, Mártires', month: 1, day: 19),
    CatholicFeast(name: 'São Canuto, Mártir', month: 1, day: 19),
    CatholicFeast(name: 'São Fabião, Papa, e São Sebastião, Mártires', month: 1, day: 20),
    CatholicFeast(name: 'Santa Inês, Virgem e Mártir', month: 1, day: 21),
    CatholicFeast(name: 'Santos Vicente e Anastácio, Mártires', month: 1, day: 22),
    CatholicFeast(name: 'São Raimundo de Penafort', month: 1, day: 23, isFullAbstinence: true),
    CatholicFeast(name: 'São Timóteo, Bispo e Mártir', month: 1, day: 24),
    CatholicFeast(name: 'Conversão de São Paulo, Apóstolo', month: 1, day: 25),
    CatholicFeast(name: 'São Policarpo, Bispo e Mártir', month: 1, day: 26),
    CatholicFeast(name: 'São João Crisóstomo, Bispo, Confessor e Doutor da Igreja', month: 1, day: 27),
    CatholicFeast(name: 'São Pedro Nolasco, Confessor', month: 1, day: 28),
    CatholicFeast(name: 'Santa Inês (2º dia)', month: 1, day: 28),
    CatholicFeast(name: 'São Francisco de Sales, Bispo, Confessor e Doutor da Igreja', month: 1, day: 29),
    CatholicFeast(name: 'Santa Martina, Virgem e Mártir', month: 1, day: 30, isFullAbstinence: true),
    CatholicFeast(name: 'São João Bosco, Confessor', month: 1, day: 31),

    // February
    CatholicFeast(name: 'São Inácio de Antioquia, Bispo e Mártir', month: 2, day: 1),
    CatholicFeast(name: 'Purificação de Nossa Senhora', month: 2, day: 2, isHolyDayOfObligation: true),
    CatholicFeast(name: 'São Brás, Bispo e Mártir', month: 2, day: 3),
    CatholicFeast(name: 'Santo André Corsini, Bispo e Confessor', month: 2, day: 4),
    CatholicFeast(name: 'Santa Ágata, Virgem e Mártir', month: 2, day: 5),
    CatholicFeast(name: 'São Tito, Bispo e Confessor', month: 2, day: 6, isFullAbstinence: true),
    CatholicFeast(name: 'Santa Dorotéia, Virgem e Mártir', month: 2, day: 6),
    CatholicFeast(name: 'São Romualdo, Abade', month: 2, day: 7),
    CatholicFeast(name: 'São João de Matha, Confessor', month: 2, day: 8),
    CatholicFeast(name: 'São Cirilo de Alexandria, Bispo', month: 2, day: 9),
    CatholicFeast(name: 'Santa Apolónia, Virgem e Mártir', month: 2, day: 9),
    CatholicFeast(name: 'Santa Escolástica, Virgem', month: 2, day: 10),
    CatholicFeast(name: 'Aparição de Nossa Senhora em Lourdes', month: 2, day: 11),
    CatholicFeast(name: 'Sete Fundadores da Ordem Servita, Confessores', month: 2, day: 12),
    CatholicFeast(name: 'SS. Faustino e Jovita, Mártires', month: 2, day: 15),
    CatholicFeast(name: 'São Simeão, Bispo e Mártir', month: 2, day: 18),
    CatholicFeast(name: 'Cátedra de São Pedro', month: 2, day: 22),
    CatholicFeast(name: 'São Paulo, Apóstolo', month: 2, day: 22),
    CatholicFeast(name: 'São Pedro Damião, Bispo e Doutor da Igreja', month: 2, day: 23),
    CatholicFeast(name: 'São Timóteo, Bispo e Mártir', month: 2, day: 23),
    CatholicFeast(name: 'São Matias, Apóstolo', month: 2, day: 24),
    CatholicFeast(name: 'São Gabriel da Dolorosa, Confessor', month: 2, day: 27, isFullAbstinence: true),

    // March
    CatholicFeast(name: 'São Brás, Bispo e Mártir', month: 3, day: 2, isFastingDay: true),
    CatholicFeast(name: 'São Lúcio I, Papa e Mártir', month: 3, day: 4, isFastingDay: true),
    CatholicFeast(name: 'Santíssimas Perpetua e Felicitas, Mártires', month: 3, day: 6, isFullAbstinence: true, isFastingDay: true),
    CatholicFeast(name: 'São Tomás de Aquino, Confessor e Doutor da Igreja', month: 3, day: 7, isFastingDay: true),
    CatholicFeast(name: 'Santa Francisca Romana, Viúva', month: 3, day: 9, isFastingDay: true),
    CatholicFeast(name: 'Santos Quarenta Mártires', month: 3, day: 10, isFastingDay: true),
    CatholicFeast(name: 'São Gregório Magno, Papa e Doutor da Igreja', month: 3, day: 12, isFastingDay: true),
    CatholicFeast(name: 'São Patrício, Bispo e Confessor', month: 3, day: 17, isFastingDay: true),
    CatholicFeast(name: 'São Cirilo de Jerusalém, Bispo e Doutor da Igreja', month: 3, day: 18, isFastingDay: true),
    CatholicFeast(name: 'São José, Esposo de Nossa Senhora', month: 3, day: 19, isHolyDayOfObligation: true, isFastingDay: true),
    CatholicFeast(name: 'São Bento, Abade', month: 3, day: 21, isFastingDay: true),
    CatholicFeast(name: 'São Isidoro Lavrador', month: 3, day: 22),
    CatholicFeast(name: 'São Gabriel, Arcanjo', month: 3, day: 24, isFastingDay: true),
    CatholicFeast(name: 'Nossa Senhora das Dores', month: 3, day: 27, isFullAbstinence: true, isFastingDay: true),
    CatholicFeast(name: 'São João Capistrano, Confessor', month: 3, day: 28, isFastingDay: true),
    CatholicFeast(name: 'Anunciação do Senhor', month: 3, day: 25),

    // April
    CatholicFeast(name: 'São Vicente Ferrer, Confessor', month: 4, day: 5),
    CatholicFeast(name: 'São Leão I, Papa, Confessor e Doutor da Igreja', month: 4, day: 11),
    CatholicFeast(name: 'Santo Anselmo, Bispo, Confessor e Doutor da Igreja', month: 4, day: 21),
    CatholicFeast(name: 'Santos Sotero e Caio, Papas e Mártires', month: 4, day: 22),
    CatholicFeast(name: 'São Jorge, Mártir', month: 4, day: 23),
    CatholicFeast(name: 'São Fidelis de Sigmaringa, Mártir', month: 4, day: 24, isFullAbstinence: true),
    CatholicFeast(name: 'São Marcos, Evangelista', month: 4, day: 25),
    CatholicFeast(name: 'Litanias Maiores', month: 4, day: 25),
    CatholicFeast(name: 'Santos Cleto e Marcelino, Papas e Mártires', month: 4, day: 26),
    CatholicFeast(name: 'São Pedro Canísio, Confessor e Doutor da Igreja', month: 4, day: 27),
    CatholicFeast(name: 'São Paulo da Cruz, Confessor', month: 4, day: 28),
    CatholicFeast(name: 'São Pedro de Verona, Mártir', month: 4, day: 29),
    CatholicFeast(name: 'Santa Catarina de Siena, Virgem e Doutora da Igreja', month: 4, day: 30),

    // May
    CatholicFeast(name: 'São Filipe e São Tiago, Apóstolos', month: 5, day: 1, isFullAbstinence: true),
    CatholicFeast(name: 'São Atanásio, Bispo, Confessor e Doutor da Igreja', month: 5, day: 2),
    CatholicFeast(name: 'Solemnidade de São José', month: 5, day: 3),
    CatholicFeast(name: 'Santa Mónica, Viúva', month: 5, day: 4),
    CatholicFeast(name: 'São Pio V, Papa e Confessor', month: 5, day: 5),
    CatholicFeast(name: 'São João ante Portam Latinam', month: 5, day: 6),
    CatholicFeast(name: 'São Estanislau, Bispo e Mártir', month: 5, day: 7),
    CatholicFeast(name: 'Aparição de São Miguel Arcanjo', month: 5, day: 8, isFullAbstinence: true),
    CatholicFeast(name: 'São Gregório Nazianzeno, Bispo e Doutor da Igreja', month: 5, day: 9),
    CatholicFeast(name: 'Santo Antonino, Bispo e Confessor', month: 5, day: 10),
    CatholicFeast(name: 'SS. Gordiano e Epimaco, Mártires', month: 5, day: 10),
    CatholicFeast(name: 'São Nereu, Mártir', month: 5, day: 12),
    CatholicFeast(name: 'São Roberto Belarmino, Bispo e Doutor da Igreja', month: 5, day: 13),
    CatholicFeast(name: 'São Bonifácio, Mártir', month: 5, day: 14),
    CatholicFeast(name: 'São João Baptista de La Salle, Confessor', month: 5, day: 15, isFullAbstinence: true),
    CatholicFeast(name: 'São Vidal, Mártir', month: 5, day: 18),
    CatholicFeast(name: 'São Pedro Celestino, Papa e Confessor', month: 5, day: 19),
    CatholicFeast(name: 'Santa Petronila, Virgem', month: 5, day: 19),
    CatholicFeast(name: 'São Bernardino de Siena, Confessor', month: 5, day: 20),
    CatholicFeast(name: 'São Gregório VII, Papa e Confessor', month: 5, day: 25),
    CatholicFeast(name: 'São Filipe Néri, Confessor', month: 5, day: 26),
    CatholicFeast(name: 'São Beda o Venerável, Confessor e Doutor da Igreja', month: 5, day: 27),
    CatholicFeast(name: 'São João I, Papa e Mártir', month: 5, day: 27),
    CatholicFeast(name: 'Santo Agostinho de Cantuária, Bispo e Confessor', month: 5, day: 28),
    CatholicFeast(name: 'Santa Maria Madalena de Pazzoi, Virgem', month: 5, day: 29),
    CatholicFeast(name: 'São Félix I, Papa e Mártir', month: 5, day: 30),
    CatholicFeast(name: 'Domingo da Santíssima Trindade', month: 5, day: 31),
    CatholicFeast(name: 'Rainha de Todos os Santos', month: 5, day: 31),

    // June
    CatholicFeast(name: 'Santa Ângela Mérici, Virgem', month: 6, day: 1),
    CatholicFeast(name: 'São Marcelino e Companheiros, Mártires', month: 6, day: 2),
    CatholicFeast(name: 'São Francisco Caracciolo, Confessor', month: 6, day: 4),
    CatholicFeast(name: 'São Bonifácio, Bispo e Mártir', month: 6, day: 5, isFullAbstinence: true),
    CatholicFeast(name: 'São Norberto, Bispo', month: 6, day: 6),
    CatholicFeast(name: 'SS. Primo e Felicianus, Mártires', month: 6, day: 9),
    CatholicFeast(name: 'Santa Margarida, Rainha, Viúva', month: 6, day: 10),
    CatholicFeast(name: 'São Barnabé, Apóstolo', month: 6, day: 11),
    CatholicFeast(name: 'São Basílides e Companheiros, Mártires', month: 6, day: 12),
    CatholicFeast(name: 'Santo António de Pádua, Confessor e Doutor da Igreja', month: 6, day: 13),
    CatholicFeast(name: 'São Basílio o Grande, Bispo e Doutor da Igreja', month: 6, day: 14),
    CatholicFeast(name: 'São Efrém, Diácono e Doutor da Igreja', month: 6, day: 18),
    CatholicFeast(name: 'SS. Marco e Marceliano, Mártires', month: 6, day: 18),
    CatholicFeast(name: 'Santa Juliana de Falconieri, Virgem', month: 6, day: 19, isFullAbstinence: true),
    CatholicFeast(name: 'Santos Gervásio e Protásio, Mártires', month: 6, day: 19),
    CatholicFeast(name: 'São Silverio, Papa e Mártir', month: 6, day: 20),
    CatholicFeast(name: 'São Luís de Gonzaga, Confessor', month: 6, day: 21),
    CatholicFeast(name: 'São Paulino, Bispo e Confessor', month: 6, day: 22),
    CatholicFeast(name: 'Véspera do Nascimento de São João Batista', month: 6, day: 23),
    CatholicFeast(name: 'Nascimento de São João Batista', month: 6, day: 24, isHolyDayOfObligation: true),
    CatholicFeast(name: 'Santo Agostinho de Cantuária', month: 6, day: 25),
    CatholicFeast(name: 'Santos João e Paulo, Mártires', month: 6, day: 26, isFullAbstinence: true),
    CatholicFeast(name: 'Santo Ireneu, Bispo e Mártir', month: 6, day: 28),
    CatholicFeast(name: 'Véspera dos Santos Pedro e Paulo', month: 6, day: 28),
    CatholicFeast(name: 'Santos Pedro e Paulo, Apóstolos', month: 6, day: 29, isHolyDayOfObligation: true),
    CatholicFeast(name: 'Comemoração de São Paulo, Apóstolo', month: 6, day: 30),

    // July
    CatholicFeast(name: 'Santíssimo Sangue de Nosso Senhor Jesus Cristo', month: 7, day: 1),
    CatholicFeast(name: 'Visitação de Nossa Senhora', month: 7, day: 2),
    CatholicFeast(name: 'SS. Processo e Martiniano, Mártires', month: 7, day: 2),
    CatholicFeast(name: 'São Leão II, Papa e Mártir', month: 7, day: 3, isFullAbstinence: true),
    CatholicFeast(name: 'Octavo dia dos Santos Pedro e Paulo', month: 7, day: 4),
    CatholicFeast(name: 'Santo António Maria Zaccaria, Bispo', month: 7, day: 5),
    CatholicFeast(name: 'Octavo dia dos Santos Pedro e Paulo', month: 7, day: 6),
    CatholicFeast(name: 'Santos Cirilo e Metódio, Bispos e Confessores', month: 7, day: 7),
    CatholicFeast(name: 'Santa Isabel, Rainha e Viúva', month: 7, day: 8),
    CatholicFeast(name: 'Sete Santos Irmãos Mártires', month: 7, day: 10, isFullAbstinence: true),
    CatholicFeast(name: 'Santa Rufina e Secunda, Virgens e Mártires', month: 7, day: 10),
    CatholicFeast(name: 'São Pio I, Papa e Mártir', month: 7, day: 11),
    CatholicFeast(name: 'São João Gualberto, Abade', month: 7, day: 12),
    CatholicFeast(name: 'SS. Nabor e Félix, Mártires', month: 7, day: 12),
    CatholicFeast(name: 'Santo Anacleto, Papa e Mártir', month: 7, day: 13),
    CatholicFeast(name: 'São Boaventura, Bispo, Confessor e Doutor da Igreja', month: 7, day: 14),
    CatholicFeast(name: 'Santo Henrique, Imperador e Confessor', month: 7, day: 15),
    CatholicFeast(name: 'Nossa Senhora do Carmo', month: 7, day: 16),
    CatholicFeast(name: 'São Aleixo, Confessor', month: 7, day: 17, isFullAbstinence: true),
    CatholicFeast(name: 'São Camilo de Lellis, Confessor', month: 7, day: 18),
    CatholicFeast(name: 'Santa Sinforosa e seus sete filhos, Mártires', month: 7, day: 18),
    CatholicFeast(name: 'São Vicente de Paulo, Confessor', month: 7, day: 19),
    CatholicFeast(name: 'São Jerónimo Emiliani, Confessor', month: 7, day: 20),
    CatholicFeast(name: 'Santa Margarida, Virgem e Mártir', month: 7, day: 20),
    CatholicFeast(name: 'Santa Praxedes, Virgem e Mártir', month: 7, day: 21),
    CatholicFeast(name: 'Santa Maria Madalena, Penitente', month: 7, day: 22),
    CatholicFeast(name: 'Santo Apolinário, Mártir', month: 7, day: 23),
    CatholicFeast(name: 'São Libório, Bispo', month: 7, day: 23),
    CatholicFeast(name: 'Santo Ignatius de Loyola', month: 7, day: 23),
    CatholicFeast(name: 'Santa Cristina, Virgem e Mártir', month: 7, day: 24, isFullAbstinence: true),
    CatholicFeast(name: 'São Tiago o Maior, Apóstolo', month: 7, day: 25),
    CatholicFeast(name: 'Santa Ana, Mãe de Nossa Senhora', month: 7, day: 26),
    CatholicFeast(name: 'São Pantaleão, Mártir', month: 7, day: 27),
    CatholicFeast(name: 'Santos Nazário, Celsus, Víctor I, e Inocêncio I, Mártires', month: 7, day: 28),
    CatholicFeast(name: 'Santa Marta, Virgem', month: 7, day: 29),
    CatholicFeast(name: 'SS. Félix, Simplicio, Faustino e Beatriz, Mártires', month: 7, day: 29),
    CatholicFeast(name: 'SS. Abdon e Sennen, Mártires', month: 7, day: 30),
    CatholicFeast(name: 'Santo Inácio de Loyola', month: 7, day: 31, isFullAbstinence: true),

    // August
    CatholicFeast(name: 'Santas Cadeias de São Pedro', month: 8, day: 1),
    CatholicFeast(name: 'Santos Macabeus, Mártires', month: 8, day: 1),
    CatholicFeast(name: 'São Afonso Maria de Ligório, Bispo e Doutor da Igreja', month: 8, day: 2),
    CatholicFeast(name: 'Invenção do Corpo de São Estêvão, Primeiro Mártir', month: 8, day: 3),
    CatholicFeast(name: 'São Domingos de Gusmão, Confessor', month: 8, day: 4),
    CatholicFeast(name: 'Dedicácia da Igreja de Nossa Senhora das Neves', month: 8, day: 5),
    CatholicFeast(name: 'Transfiguração do Senhor', month: 8, day: 6),
    CatholicFeast(name: 'São Sisto II e Companheiros, Mártires', month: 8, day: 6),
    CatholicFeast(name: 'São Caetano, Confessor', month: 8, day: 7, isFullAbstinence: true),
    CatholicFeast(name: 'São Donato, Bispo e Mártir', month: 8, day: 7),
    CatholicFeast(name: 'São Ciriaco e Companheiros, Mártires', month: 8, day: 8),
    CatholicFeast(name: 'Véspera de São Lourenço', month: 8, day: 9),
    CatholicFeast(name: 'São Lourenço, Mártir', month: 8, day: 10),
    CatholicFeast(name: 'SS. Tibúrcio e Susana, Mártires', month: 8, day: 11),
    CatholicFeast(name: 'Santa Clara, Virgem', month: 8, day: 12),
    CatholicFeast(name: 'SS. Hipólito e Cassiano, Mártires', month: 8, day: 13),
    CatholicFeast(name: 'Véspera da Assunção de Nossa Senhora', month: 8, day: 14, isFullAbstinence: true),
    CatholicFeast(name: 'São Eusébio, Mártir', month: 8, day: 14),
    CatholicFeast(name: 'Assunção de Nossa Senhora', month: 8, day: 15, isHolyDayOfObligation: true),
    CatholicFeast(name: 'São Joaquim, Pai de Nossa Senhora', month: 8, day: 16),
    CatholicFeast(name: 'São Jacinto, Confessor', month: 8, day: 17),
    CatholicFeast(name: 'Santo Agostinho de Hipona', month: 8, day: 18),
    CatholicFeast(name: 'São João Eudes, Confessor', month: 8, day: 19),
    CatholicFeast(name: 'São Bernardo, Abade e Doutor da Igreja', month: 8, day: 20),
    CatholicFeast(name: 'Santa Joana Frances de Chantal, Viúva', month: 8, day: 21, isFullAbstinence: true),
    CatholicFeast(name: 'Sagrado Coração de Nossa Senhora', month: 8, day: 22),
    CatholicFeast(name: 'SS. Timóteo e Companheiros, Mártires', month: 8, day: 22),
    CatholicFeast(name: 'São Filipe Benizzi, Confessor', month: 8, day: 23),
    CatholicFeast(name: 'São Bartolomeu, Apóstolo', month: 8, day: 24),
    CatholicFeast(name: 'São Luís, Rei e Confessor', month: 8, day: 25),
    CatholicFeast(name: 'São Zefirino, Papa e Mártir', month: 8, day: 26),
    CatholicFeast(name: 'São José Calasanz, Confessor', month: 8, day: 27),
    CatholicFeast(name: 'Santo Agostinho de Hipona', month: 8, day: 28, isFullAbstinence: true),
    CatholicFeast(name: 'São Hermes, Mártir', month: 8, day: 28),
    CatholicFeast(name: 'Decapitação de São João Batista', month: 8, day: 29),
    CatholicFeast(name: 'Santa Sabina, Mártir', month: 8, day: 29),
    CatholicFeast(name: 'Santa Rosa de Lima, Virgem', month: 8, day: 30),
    CatholicFeast(name: 'São Félix e Adaucto, Mártires', month: 8, day: 30),
    CatholicFeast(name: 'São Raimundo Nonato, Confessor', month: 8, day: 31),

    // September
    CatholicFeast(name: 'São Egídio, Abade', month: 9, day: 1),
    CatholicFeast(name: 'Santos Doze Irmãos, Mártires', month: 9, day: 1),
    CatholicFeast(name: 'São Estêvão, Rei e Confessor', month: 9, day: 2),
    CatholicFeast(name: 'Santo Agostinho de Hipona', month: 9, day: 3, isFastingDay: true),
    CatholicFeast(name: 'São Lourenço Justiniano, Bispo e Confessor', month: 9, day: 5),
    CatholicFeast(name: 'Natal de Nossa Senhora', month: 9, day: 8),
    CatholicFeast(name: 'São Adrián, Mártir', month: 9, day: 8),
    CatholicFeast(name: 'São Pedro Claver, Confessor', month: 9, day: 9),
    CatholicFeast(name: 'São Gorgónio, Mártir', month: 9, day: 9),
    CatholicFeast(name: 'São Nicolau de Tolentino, Confessor', month: 9, day: 10),
    CatholicFeast(name: 'SS. Protus e Jacinto, Mártires', month: 9, day: 11, isFullAbstinence: true),
    CatholicFeast(name: 'Santíssimo Nome de Nossa Senhora', month: 9, day: 12),
    CatholicFeast(name: 'Exaltação da Santa Cruz', month: 9, day: 14),
    CatholicFeast(name: 'Sete Dores de Nossa Senhora', month: 9, day: 15),
    CatholicFeast(name: 'São Nicomedes, Mártir', month: 9, day: 15),
    CatholicFeast(name: 'Santos Cornélio e Cipriano, Papa e Bispo, Mártires', month: 9, day: 16),
    CatholicFeast(name: 'Impressão das Chagas de São Francisco', month: 9, day: 17),
    CatholicFeast(name: 'São José de Cupertino, Confessor', month: 9, day: 18),
    CatholicFeast(name: 'São Januário e Companheiros, Mártires', month: 9, day: 19),
    CatholicFeast(name: 'São Mateus, Apóstolo e Evangelista', month: 9, day: 21),
    CatholicFeast(name: 'São Tomás de Vila Nova, Bispo e Confessor', month: 9, day: 22),
    CatholicFeast(name: 'Santos Maurício e Companheiros, Mártires', month: 9, day: 22),
    CatholicFeast(name: 'São Linus, Papa e Mártir', month: 9, day: 23),
    CatholicFeast(name: 'Santa Tecla, Virgem e Mártir', month: 9, day: 23),
    CatholicFeast(name: 'Nossa Senhora da Redenção', month: 9, day: 24),
    CatholicFeast(name: 'São Isaac Jogues e João de Brébeuf, Mártires', month: 9, day: 26),
    CatholicFeast(name: 'Santa Cipriano e Santa Justina, Mártires', month: 9, day: 26),
    CatholicFeast(name: 'Santos Cosme e Damião, Mártires', month: 9, day: 27),
    CatholicFeast(name: 'São Venceslau, Duque e Mártir', month: 9, day: 28),
    CatholicFeast(name: 'Dedicação de São Miguel Arcanjo', month: 9, day: 29),
    CatholicFeast(name: 'São Jerónimo, Sacerdote e Doutor da Igreja', month: 9, day: 30),

    // October
    CatholicFeast(name: 'São Remégio, Bispo e Confessor', month: 10, day: 1),
    CatholicFeast(name: 'Santos Anjos Guardiões', month: 10, day: 2, isFullAbstinence: true),
    CatholicFeast(name: 'Santa Teresa de Lisieux, Virgem', month: 10, day: 3),
    CatholicFeast(name: 'São Francisco de Assis, Confessor', month: 10, day: 4),
    CatholicFeast(name: 'SS. Plácido e Companheiros, Mártires', month: 10, day: 5),
    CatholicFeast(name: 'São Bruno, Confessor', month: 10, day: 6),
    CatholicFeast(name: 'Santo Rosário de Nossa Senhora', month: 10, day: 7),
    CatholicFeast(name: 'São Marcos I, Papa e Confessor', month: 10, day: 7),
    CatholicFeast(name: 'Santa Brígida, Viúva', month: 10, day: 8),
    CatholicFeast(name: 'SS. Sérgio, Bacus, Marcelo e Apuleu, Mártires', month: 10, day: 8),
    CatholicFeast(name: 'São João Leonard, Confessor', month: 10, day: 9, isFullAbstinence: true),
    CatholicFeast(name: 'São Dionísio, Rustico e Eleutério, Mártires', month: 10, day: 9),
    CatholicFeast(name: 'São Francisco Borgia, Confessor', month: 10, day: 10),
    CatholicFeast(name: 'Maternidade de Nossa Senhora', month: 10, day: 11),
    CatholicFeast(name: 'São Eduardo, Rei e Confessor', month: 10, day: 13),
    CatholicFeast(name: 'São Calisto I, Papa e Mártir', month: 10, day: 14),
    CatholicFeast(name: 'Santa Teresa de Ávila, Virgem', month: 10, day: 15),
    CatholicFeast(name: 'Santa Hedwiges, Viúva', month: 10, day: 16, isFullAbstinence: true),
    CatholicFeast(name: 'Santa Margarida Maria Alacoque, Virgem', month: 10, day: 17),
    CatholicFeast(name: 'São Lucas, Evangelista', month: 10, day: 18),
    CatholicFeast(name: 'São Pedro de Alcântara, Confessor', month: 10, day: 19),
    CatholicFeast(name: 'São João Cantiano, Confessor', month: 10, day: 20),
    CatholicFeast(name: 'Santo Hilarião, Abade', month: 10, day: 21),
    CatholicFeast(name: 'SS. Úrsula e Companheiras, Virgens e Mártires', month: 10, day: 21),
    CatholicFeast(name: 'Santo Arcanjo Rafael', month: 10, day: 24),
    CatholicFeast(name: 'SS. Crisanto e Daria, Mártires', month: 10, day: 25),
    CatholicFeast(name: 'São Evaristo, Papa e Mártir', month: 10, day: 26),
    CatholicFeast(name: 'Véspera dos Santos Simão e Judas', month: 10, day: 27),
    CatholicFeast(name: 'Santos Simão e Judas, Apóstolos', month: 10, day: 28),
    CatholicFeast(name: 'Véspera de Todos os Santos', month: 10, day: 31, isPartialAbstinence: true),

    // November
    CatholicFeast(name: 'Todos os Santos', month: 11, day: 1, isHolyDayOfObligation: true),
    CatholicFeast(name: 'Comemoração de Todos os Fiéis Defuntos', month: 11, day: 2),
    CatholicFeast(name: 'Octavo dia de Todos os Santos', month: 11, day: 3),
    CatholicFeast(name: 'São Carlos Borromeu, Bispo e Confessor', month: 11, day: 4),
    CatholicFeast(name: 'SS. Vital e Agrícola, Mártires', month: 11, day: 4),
    CatholicFeast(name: 'Octavo dia de Todos os Santos', month: 11, day: 5),
    CatholicFeast(name: 'Octavo dia de Todos os Santos', month: 11, day: 6, isFullAbstinence: true),
    CatholicFeast(name: 'Octavo dia de Todos os Santos', month: 11, day: 7),
    CatholicFeast(name: 'Santos Quatro Mártires Coroados', month: 11, day: 8),
    CatholicFeast(name: 'Dedicácia da Basília do Salvador', month: 11, day: 9),
    CatholicFeast(name: 'São Teodoro, Mártir', month: 11, day: 9),
    CatholicFeast(name: 'Santo André Avelino, Confessor', month: 11, day: 10),
    CatholicFeast(name: 'SS. Trifão e Respício, Mártires', month: 11, day: 10),
    CatholicFeast(name: 'São Martinho de Tours, Bispo e Confessor', month: 11, day: 11),
    CatholicFeast(name: 'São Mena, Mártir', month: 11, day: 11),
    CatholicFeast(name: 'São Martinho I, Papa e Mártir', month: 11, day: 12),
    CatholicFeast(name: 'São Didaco, Confessor', month: 11, day: 13, isFullAbstinence: true),
    CatholicFeast(name: 'São Josafat, Bispo e Mártir', month: 11, day: 14),
    CatholicFeast(name: 'Santo Alberto Magno, Bispo e Doutor da Igreja', month: 11, day: 15),
    CatholicFeast(name: 'Santa Gertrudes, Virgem', month: 11, day: 16),
    CatholicFeast(name: 'São Gregório Taumaturgo, Bispo e Confessor', month: 11, day: 17),
    CatholicFeast(name: 'Dedicácia das Basílicas de São Pedro e Paulo', month: 11, day: 18),
    CatholicFeast(name: 'Santa Isabel da Hungria, Viúva', month: 11, day: 19),
    CatholicFeast(name: 'São Pontaniano, Papa e Mártir', month: 11, day: 19),
    CatholicFeast(name: 'São Félix de Valois, Confessor', month: 11, day: 20, isFullAbstinence: true),
    CatholicFeast(name: 'Apresentação de Nossa Senhora', month: 11, day: 21),
    CatholicFeast(name: 'Santa Cecília, Virgem e Mártir', month: 11, day: 22),
    CatholicFeast(name: 'São Clemente I, Papa e Mártir', month: 11, day: 23),
    CatholicFeast(name: 'Santa Felicitas, Mártir', month: 11, day: 23),
    CatholicFeast(name: 'São João da Cruz, Confessor e Doutor da Igreja', month: 11, day: 24),
    CatholicFeast(name: 'São Crisógono, Mártir', month: 11, day: 24),
    CatholicFeast(name: 'Santa Catarina de Alexandria, Virgem e Mártir', month: 11, day: 25),
    CatholicFeast(name: 'Santo Silvestre, Abade', month: 11, day: 26),
    CatholicFeast(name: 'São Pedro de Alexandria, Bispo e Mártir', month: 11, day: 26),
    CatholicFeast(name: 'São Saturnino, Mártir', month: 11, day: 29),
    CatholicFeast(name: 'Santo André, Apóstolo', month: 11, day: 30, isHolyDayOfObligation: true),

    // December
    CatholicFeast(name: 'Santa Brígida', month: 12, day: 1),
    CatholicFeast(name: 'São Nicolau de Tolentino', month: 12, day: 1),
    CatholicFeast(name: 'São Bibiana, Virgem e Mártir', month: 12, day: 2),
    CatholicFeast(name: 'São Francisco Xavier, Confessor', month: 12, day: 3),
    CatholicFeast(name: 'São Crisólogo, Bispo e Doutor', month: 12, day: 4),
    CatholicFeast(name: 'Santa Bárbara, Virgem e Mártir', month: 12, day: 4, isFullAbstinence: true),
    CatholicFeast(name: 'Santo Sabas, Abade', month: 12, day: 5),
    CatholicFeast(name: 'São Nicolau, Bispo e Confessor', month: 12, day: 6),
    CatholicFeast(name: 'Santo Ambrósio, Bispo e Doutor da Igreja', month: 12, day: 7),
    CatholicFeast(name: 'Imaculada Conceição de Nossa Senhora', month: 12, day: 8, isHolyDayOfObligation: true),
    CatholicFeast(name: 'Octavo dia da Imaculada Conceição', month: 12, day: 9),
    CatholicFeast(name: 'São Melquisedec, Papa e Mártir', month: 12, day: 10),
    CatholicFeast(name: 'São Dâmaso I, Papa e Confessor', month: 12, day: 11, isFullAbstinence: true),
    CatholicFeast(name: 'Octavo dia da Imaculada Conceição', month: 12, day: 12),
    CatholicFeast(name: 'Santa Luzia, Virgem e Mártir', month: 12, day: 13),
    CatholicFeast(name: 'São Eusébio, Bispo e Mártir', month: 12, day: 16),
    CatholicFeast(name: 'Véspera de São Tomás, Apóstolo', month: 12, day: 20),
    CatholicFeast(name: 'São Tomás, Apóstolo', month: 12, day: 21),
    CatholicFeast(name: 'Santa Francisca Xavier Cabrini, Virgem', month: 12, day: 22),
    CatholicFeast(name: 'Véspera do Nascimento', month: 12, day: 24),
    CatholicFeast(name: 'Natal do Senhor', month: 12, day: 25, isHolyDayOfObligation: true),
    CatholicFeast(name: 'Santa Anastásia, Mártir', month: 12, day: 25),
    CatholicFeast(name: 'São Estêvão, Protomártir', month: 12, day: 26),
    CatholicFeast(name: 'São João, Apóstolo e Evangelista', month: 12, day: 27),
    CatholicFeast(name: 'Santos Inocentes, Mártires', month: 12, day: 28),
    CatholicFeast(name: 'São Tomás de Canterbury, Bispo e Mártir', month: 12, day: 29),
    CatholicFeast(name: 'Octavo dia do Natal', month: 12, day: 30),
    CatholicFeast(name: 'São Silvestre I, Papa e Confessor', month: 12, day: 31),
  ];

  /// Get feast for a specific date.
  ///
  /// Year-aware (as of PR2 of the calendar refresh).
  ///
  /// Precedence: moveable feasts are checked first; if the date is a
  /// Sundays / Solemnities / week-day moveable observance (Easter,
  /// Ascension, Pentecost, Ash Wednesday, Christ the King, etc.), it
  /// wins over any same-date saint's memorial in the static table.
  /// This matches traditional Catholic liturgical precedence where a
  /// seasonal Solemnity is celebrated and the saint is commemorated
  /// optionally (often moved to the closest free day).
  ///
  /// For dates without a moveable-feast projection, the static
  /// fixed-table saints and holy days are returned.
  static CatholicFeast? getFeastForDate(DateTime date) {
    // Moveable feasts win over static saints.
    for (final mf in MoveableFeasts.forYear(date.year)) {
      if (mf.date.year == date.year &&
          mf.date.month == date.month &&
          mf.date.day == date.day) {
        return mf.toCatholicFeast();
      }
    }
    // Static (fixed-date) table is the fallback.
    for (final feast in feasts) {
      if (feast.month == date.month && feast.day == date.day) {
        return feast;
      }
    }
    return null;
  }

  /// Calendar-aware day lookup, exposed for tests and tooling that
  /// already has the year in hand. Equivalent to
  /// getFeastForDate(DateTime(year, month, day)).
  static CatholicFeast? getFeastForYmd(int year, int month, int day) =>
      getFeastForDate(DateTime(year, month, day));

  /// Get all feasts for a specific month.
  ///
  /// Composes the static (fixed-date) feast table with the
  /// year-aware moveable-feast projector. The result is correct for
  /// any year, not just 2026.
  static List<CatholicFeast> getFeastsForMonth(int year, int month) {
    final List<CatholicFeast> monthFeasts = [];

    // Fixed-date feasts from the static table.
    for (final feast in feasts) {
      if (feast.month == month) {
        monthFeasts.add(feast);
      }
    }

    // Moveable feasts projected for the requested year.
    for (final mf in MoveableFeasts.forYear(year)) {
      if (mf.date.month == month) {
        monthFeasts.add(mf.toCatholicFeast());
      }
    }

    return monthFeasts..sort((a, b) => a.day.compareTo(b.day));
  }

  /// Calculate Easter Sunday for a given year using the Anonymous
  /// Gregorian algorithm. Public so tests can pin the moveable-feast
  /// pipeline independently of the static feast table.
  static DateTime easterForYear(int year) => _calculateEaster(year);

  /// Calculate Easter Sunday using Anonymous Gregorian algorithm
  static DateTime _calculateEaster(int year) {
    final a = year % 19;
    final b = year ~/ 100;
    final c = year % 100;
    final d = b ~/ 4;
    final e = b % 4;
    final f = (b + 8) ~/ 25;
    final g = (b - f + 1) ~/ 3;
    final h = (19 * a + b - d - g + 15) % 30;
    final i = c ~/ 4;
    final k = c % 4;
    final l = (32 + 2 * e + 2 * i - h - k) % 7;
    final m = (a + 11 * h + 22 * l) ~/ 451;
    final month = (h + l - 7 * m + 114) ~/ 31;
    final day = ((h + l - 7 * m + 114) % 31) + 1;
    return DateTime(year, month, day);
  }
}
