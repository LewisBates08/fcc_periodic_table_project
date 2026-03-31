#!/bin/bash
#handles input 
input="$1"

# Handle empty input
if [ -z "$1" ]; then
  echo "Please provide an element as an argument."
  exit 0
fi

# Query database
#selects atomic number,name and symbol from elements table
#as well as type from type link table, atomic mass etc from properties
result=$(psql -U freecodecamp -d periodic_table -t --no-align -c "
SELECT e.atomic_number, e.name, e.symbol,
       t.type, p.atomic_mass,
       p.melting_point_celsius, p.boiling_point_celsius
FROM elements e
JOIN properties p USING(atomic_number)
JOIN types t USING(type_id)
WHERE e.atomic_number::TEXT = '$input'
   OR e.symbol = '$input'
   OR e.name ILIKE '$input';
")
#does a join on elements and types based on equal atomic numbers and types
#only selects information for records where the atomic_number, symbol, or name is equal to the user input
# Handle no result
if [ -z "$result" ]; then
  echo "I could not find that element in the database."
  exit 0
fi

# Split result (pipe-delimited)
IFS="|" read atomic_number name symbol type mass melting boiling <<< "$result"

# Output EXACT format
echo "The element with atomic number $atomic_number is $name ($symbol). It's a $type, with a mass of $mass amu. $name has a melting point of $melting celsius and a boiling point of $boiling celsius."