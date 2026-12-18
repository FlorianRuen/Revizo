import 'car_makes.dart';

/// The generations of the most common model families, with their years
/// (spec 0015). Names and years as French Wikipedia gives them, checked
/// on 2026-12-18: the generation's years on the family's page, or the
/// dates of sale in its text when the page contradicts itself. `to` is
/// `null` while the generation is still sold.
///
/// A family listed here is replaced, in the model list, by its
/// generations, oldest first.
const carGenerations = <String, Map<String, List<CarGeneration>>>{
  'Renault': {
    'Twingo': [
      CarGeneration('Twingo I', 1993, 2007),
      CarGeneration('Twingo II', 2007, 2014),
      CarGeneration('Twingo III', 2014, 2024),
      CarGeneration('Twingo IV', 2026, null),
    ],
    'Clio': [
      CarGeneration('Clio I', 1990, 1999),
      CarGeneration('Clio II', 1998, 2012),
      CarGeneration('Clio III', 2005, 2014),
      CarGeneration('Clio IV', 2012, 2020),
      CarGeneration('Clio V', 2019, 2026),
      CarGeneration('Clio VI', 2026, null),
    ],
    'Mégane': [
      CarGeneration('Mégane I', 1995, 2002),
      CarGeneration('Mégane II', 2002, 2008),
      CarGeneration('Mégane III', 2008, 2016),
      CarGeneration('Mégane IV', 2016, 2024),
      CarGeneration('Mégane E-Tech', 2022, null),
    ],
    'Scénic': [
      CarGeneration('Scénic I', 1996, 2003),
      CarGeneration('Scénic II', 2003, 2009),
      CarGeneration('Scénic III', 2009, 2016),
      CarGeneration('Scénic IV', 2016, 2023),
      CarGeneration('Scénic E-Tech', 2023, null),
    ],
    'Laguna': [
      CarGeneration('Laguna I', 1994, 2001),
      CarGeneration('Laguna II', 2001, 2007),
      CarGeneration('Laguna III', 2007, 2015),
    ],
    'Espace': [
      CarGeneration('Espace I', 1984, 1991),
      CarGeneration('Espace II', 1991, 1996),
      CarGeneration('Espace III', 1996, 2002),
      CarGeneration('Espace IV', 2002, 2014),
      CarGeneration('Espace V', 2015, 2023),
      CarGeneration('Espace VI', 2023, null),
    ],
    'Kangoo': [
      CarGeneration('Kangoo I', 1997, 2010),
      CarGeneration('Kangoo II', 2007, 2021),
      CarGeneration('Kangoo III', 2021, null),
    ],
    'Captur': [
      CarGeneration('Captur I', 2013, 2019),
      CarGeneration('Captur II', 2019, null),
    ],
  },
  'Peugeot': {
    '208': [
      CarGeneration('208 I', 2012, 2019),
      CarGeneration('208 II', 2019, null),
    ],
    '2008': [
      CarGeneration('2008 I', 2013, 2019),
      CarGeneration('2008 II', 2019, null),
    ],
    '308': [
      CarGeneration('308 I', 2007, 2014),
      CarGeneration('308 II', 2013, 2021),
      CarGeneration('308 III', 2021, null),
    ],
    '3008': [
      CarGeneration('3008 I', 2008, 2016),
      CarGeneration('3008 II', 2016, 2023),
      CarGeneration('3008 III', 2023, null),
    ],
    '5008': [
      CarGeneration('5008 I', 2009, 2017),
      CarGeneration('5008 II', 2017, 2024),
      CarGeneration('5008 III', 2024, null),
    ],
    '508': [
      CarGeneration('508 I', 2011, 2018),
      CarGeneration('508 II', 2018, 2025),
    ],
    'Partner': [
      CarGeneration('Partner I', 1996, 2008),
      CarGeneration('Partner II', 2008, 2018),
      CarGeneration('Partner III', 2018, null),
    ],
  },
  'Citroën': {
    'C1': [
      CarGeneration('C1 I', 2005, 2014),
      CarGeneration('C1 II', 2014, 2022),
    ],
    'C3': [
      CarGeneration('C3 I', 2002, 2011),
      CarGeneration('C3 II', 2009, 2016),
      CarGeneration('C3 III', 2016, 2024),
      CarGeneration('C3 IV', 2024, null),
    ],
    'C4': [
      CarGeneration('C4 I', 2004, 2010),
      CarGeneration('C4 II', 2010, 2018),
      CarGeneration('C4 III', 2020, null),
    ],
    'C4 Picasso': [
      CarGeneration('C4 Picasso I', 2006, 2013),
      CarGeneration('C4 Picasso II', 2013, 2018),
    ],
    'C5': [
      CarGeneration('C5 I', 2000, 2007),
      CarGeneration('C5 II', 2008, 2017),
    ],
    'Berlingo': [
      CarGeneration('Berlingo I', 1996, 2008),
      CarGeneration('Berlingo II', 2008, 2018),
      CarGeneration('Berlingo III', 2018, null),
    ],
  },
  'Dacia': {
    'Logan': [
      CarGeneration('Logan I', 2004, 2012),
      CarGeneration('Logan II', 2012, 2022),
      CarGeneration('Logan III', 2021, null),
    ],
    'Sandero': [
      CarGeneration('Sandero I', 2008, 2012),
      CarGeneration('Sandero II', 2012, 2021),
      CarGeneration('Sandero III', 2021, null),
    ],
    'Duster': [
      CarGeneration('Duster I', 2010, 2017),
      CarGeneration('Duster II', 2018, 2024),
      CarGeneration('Duster III', 2024, null),
    ],
  },
  'Volkswagen': {
    'Golf': [
      CarGeneration('Golf III', 1991, 1997),
      CarGeneration('Golf IV', 1997, 2004),
      CarGeneration('Golf V', 2003, 2008),
      CarGeneration('Golf VI', 2008, 2012),
      CarGeneration('Golf VII', 2012, 2019),
      CarGeneration('Golf VIII', 2020, null),
    ],
    'Polo': [
      CarGeneration('Polo III', 1994, 2001),
      CarGeneration('Polo IV', 2001, 2009),
      CarGeneration('Polo V', 2009, 2017),
      CarGeneration('Polo VI', 2017, null),
    ],
    'Tiguan': [
      CarGeneration('Tiguan I', 2007, 2016),
      CarGeneration('Tiguan II', 2016, 2023),
      CarGeneration('Tiguan III', 2023, null),
    ],
    'Touran': [
      CarGeneration('Touran I', 2003, 2010),
      CarGeneration('Touran II', 2010, 2015),
      CarGeneration('Touran III', 2015, 2026),
    ],
  },
  'Opel': {
    'Corsa': [
      CarGeneration('Corsa A', 1982, 1993),
      CarGeneration('Corsa B', 1993, 2000),
      CarGeneration('Corsa C', 2000, 2006),
      CarGeneration('Corsa D', 2006, 2014),
      CarGeneration('Corsa E', 2014, 2019),
      CarGeneration('Corsa F', 2019, null),
    ],
    'Astra': [
      CarGeneration('Astra F', 1991, 1998),
      CarGeneration('Astra G', 1998, 2004),
      CarGeneration('Astra H', 2004, 2009),
      CarGeneration('Astra J', 2009, 2015),
      CarGeneration('Astra K', 2015, 2021),
      CarGeneration('Astra L', 2021, null),
    ],
    'Zafira': [
      CarGeneration('Zafira A', 1999, 2005),
      CarGeneration('Zafira B', 2005, 2014),
      CarGeneration('Zafira C', 2011, 2019),
    ],
    'Meriva': [
      CarGeneration('Meriva A', 2003, 2010),
      CarGeneration('Meriva B', 2010, 2017),
    ],
    'Vectra': [
      CarGeneration('Vectra A', 1988, 1995),
      CarGeneration('Vectra B', 1995, 2002),
      CarGeneration('Vectra C', 2002, 2009),
    ],
  },
  'Ford': {
    'Fiesta': [
      CarGeneration('Fiesta III', 1989, 1996),
      CarGeneration('Fiesta IV', 1995, 2002),
      CarGeneration('Fiesta V', 2002, 2008),
      CarGeneration('Fiesta VI', 2008, 2017),
      CarGeneration('Fiesta VII', 2017, 2023),
    ],
    'Focus': [
      CarGeneration('Focus I', 1998, 2005),
      CarGeneration('Focus II', 2004, 2011),
      CarGeneration('Focus III', 2011, 2018),
      CarGeneration('Focus IV', 2018, 2025),
    ],
    'Kuga': [
      CarGeneration('Kuga I', 2008, 2013),
      CarGeneration('Kuga II', 2013, 2020),
      CarGeneration('Kuga III', 2019, null),
    ],
  },
  'Toyota': {
    'Yaris': [
      CarGeneration('Yaris I', 1999, 2005),
      CarGeneration('Yaris II', 2005, 2011),
      CarGeneration('Yaris III', 2011, 2020),
      CarGeneration('Yaris IV', 2020, null),
    ],
    'Aygo': [
      CarGeneration('Aygo I', 2005, 2014),
      CarGeneration('Aygo II', 2014, 2021),
    ],
    'Auris': [
      CarGeneration('Auris I', 2006, 2012),
      CarGeneration('Auris II', 2012, 2018),
    ],
  },
  'Fiat': {
    'Panda': [
      CarGeneration('Panda I', 1980, 2003),
      CarGeneration('Panda II', 2003, 2012),
      CarGeneration('Panda III', 2012, null),
    ],
    'Punto': [
      CarGeneration('Punto I', 1993, 1999),
      CarGeneration('Punto II', 1999, 2010),
    ],
  },
};
