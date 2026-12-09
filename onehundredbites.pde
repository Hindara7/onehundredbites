/*
  ONE HUNDRED BITES
 */

String[] lines;   
ArrayList<Plate> plates = new ArrayList<Plate>();
Meal hovered = null;   // the meal the mouse is over (null if none)

String[] cuisines = {"British", "American", "Indian", "Afghan", "Middle Eastern",
  "Chinese", "Turkish", "Italian", "Korean", "Thai", "Other"};
String[] mealTypes = {"Breakfast", "Lunch", "Dinner", "Snack / Dessert"};

void setup() {
  size(1100, 880);
  lines = loadStrings("restaurantdata.csv");


  // plates for each cuisine: 6 on the top row, 5 on the next
  for (int i = 0; i < cuisines.length; i++) {
    float x;
    float y;
    if (i < 6) {
      x = 100 + i * 180;
      y = 210;
    } else {
      x = 190 + (i - 6) * 180;
      y = 395;
    }
    plates.add(new Plate(cuisines[i], x, y, 62, true));
  }

  // plates for each meal type
  for (int i = 0; i < mealTypes.length; i++) {
    plates.add(new Plate(mealTypes[i], 175 + i * 250, 645, 80, false));
  }
}

void draw() {
  background(215, 222, 213);

  // title and headings
  fill(89, 100, 84);
  textSize(32);
  text("One Hundred Bites", 35, 55);
  textSize(14);
  fill(0);
  text("100 meals  |  one dot = one meal  |  HOVER OVER A DOT", 35, 85);
  fill(89, 100, 84);
  text("BY CUISINE", 35, 138);
  text("BY MEAL TYPE", 35, 535);

  // work out which meal the mouse is over
  hovered = null;
  for (int i = 0; i < plates.size(); i++) {
    Plate p = plates.get(i);
    for (int j = 0; j < p.meals.size(); j++) {
      Meal m = p.meals.get(j);
      if (m.isOver()) {
        hovered = m;
      }
    }
  }
  // draw the plates (and their dots)
  for (int i = 0; i < plates.size(); i++) {
    Plate p = plates.get(i);
    p.display();
  }
  // highlight the hovered meal on every plate it appears on
  if (hovered != null) {
    for (int i = 0; i < plates.size(); i++) {
      Plate p = plates.get(i);
      for (int j = 0; j < p.meals.size(); j++) {
        Meal m = p.meals.get(j);
        if (m.id == hovered.id) {
          m.highlight();
        }
      }
    }
    hovered.showInfo();
  }

  drawKey();
}

void drawKey() {
  textSize(13);
  fill(0);
  text("Dot colour = Meal type", 35, 820);
  text("Dot colour = Where I ate", 35, 860);
  text("Dot size = Money spent ", 35, 110);
  textSize(18);
  fill(89, 100, 84);
  text("Cuisine plates ", 35, 805);
  text("Meal plates ", 35, 845);
  textSize(13);

  // meal type colours
  for (int i = 0; i < mealTypes.length; i++) {
    noStroke();
    fill(mealColour(mealTypes[i]));
    ellipse(335 + i * 120, 806, 12, 12);
    fill(0);
    text(mealTypes[i], 345 + i * 120, 810);
  }

  String[] places = {"Home", "Take-away", "Café", "Restaurant"};
  for (int i = 0; i < places.length; i++) {
    fill(whereColour(places[i]));
    ellipse(335 + i * 120, 840, 12, 12);
    fill(0);
    text(places[i], 345 + i * 120, 845);
  }
}

float money(String s) {
  s = s.replace("£", "");
  return float(s);
}

// put each cuisine on one of the plates (small ones go on "Other")
String cuisineGroup(String c) {
  if (c.equals("Lebanese")) {
    return "Middle Eastern";
  }
  if (c.equals("Louisiana Creole")) {
    return "American";
  }
  for (int i = 0; i < cuisines.length - 1; i++) {
    if (cuisines[i].equals(c)) {
      return c;
    }
  }
  return "Other";
}

String mealGroup(String m) {
  if (m.equals("Snack") || m.equals("Dessert")) {
    return "Snack / Dessert";
  }
  return m;
}


// colour for each meal type
color mealColour(String m) {
  if (m.equals("Breakfast")) {
    return color(240, 190, 40);
  } else if (m.equals("Lunch")) {
    return color(70, 160, 200);
  } else if (m.equals("Dinner")) {
    return color(95, 70, 160);
  } else {
    return color(225, 105, 150);
  }
}

// colour for each place I ate
color whereColour(String w) {
  if (w.equals("Home")) {
    return color(89, 130, 84);
  } else if (w.equals("Take-away")) {
    return color(220, 120, 40);
  } else if (w.equals("Café")) {
    return color(140, 96, 64);
  } else {
    return color(170, 40, 60);
  }
}

class Meal {
  int id;
  String food, cuisine, mealType, where, company, date, time, speed;
  float spent;
  float x, y, size;
  color col;

  Meal(String[] p, boolean byCuisine) {
    id = int(p[0]);
    where = p[1];
    mealType = mealGroup(p[2]);
    time = p[3];
    food = p[4];
    cuisine = p[5];
    spent = money(p[6]);
    company = p[7];
    speed = p[8];
    date = p[9];

    // bigger dot = more money
    size = map(8 + spent, 0, 38, 5, 15);

    if (byCuisine) {
      col = mealColour(mealType);
    } else {
      col = whereColour(where);
    }
  }

  boolean isOver() {
    return dist(mouseX, mouseY, x, y) < size / 2 + 2;
  }

  void display() {
    stroke(255);
    strokeWeight(1);
    fill(col);
    ellipse(x, y, size, size);
  }

  void highlight() {
    stroke(0);
    strokeWeight(2);
    fill(col);
    ellipse(x, y, size + 6, size + 6);
  }

  void showInfo() {
    float boxX = constrain(mouseX + 15, 5, width - 290);
    float boxY = constrain(mouseY + 15, 5, height - 130);

    stroke(0);
    strokeWeight(1);
    fill(255);
    rect(boxX, boxY, 280, 120, 8);

    noStroke();
    fill(0);
    textSize(14);
    text("#" + id + "  " + food, boxX + 10, boxY + 22);
    textSize(13);
    text(cuisine + " food - " + mealType, boxX + 10, boxY + 44);
    text(date + " at " + time, boxX + 10, boxY + 64);
    text(where + ", with: " + company, boxX + 10, boxY + 84);
    text("Spent: £" + nf(spent, 0, 2) + "   Service: " + speed, boxX + 10, boxY + 104);
  }
}

class Plate {
  String label;
  float x, y, radius;
  float total = 0;
  ArrayList<Meal> meals = new ArrayList<Meal>();

  Plate(String label, float x, float y, float radius, boolean byCuisine) {
    this.label = label;
    this.x = x;
    this.y = y;
    this.radius = radius;

    for (int r = 1; r < lines.length; r++) {
      String[] p = split(lines[r], ',');
      if (p.length >= 10) {
        String cuisine = cuisineGroup(p[5]);
        String mealType = mealGroup(p[2]);

        boolean belongs = false;
        if (byCuisine) {
          belongs = cuisine.equals(label);
        } else {
          belongs = mealType.equals(label);
        }

        if (belongs) {
          meals.add(new Meal(p, byCuisine));
          total = total + money(p[6]);
        }
      }
    }

    // arrange the dots
    int perRow;
    float gap;
    if (byCuisine) {
      perRow = 5;
      gap = 16;
    } else {
      perRow = 6;
      gap = 20;
    }
    float startX = x - (perRow - 1) * gap / 2;
    float startY;
    if (byCuisine) {
      startY = y - 25;
    } else {
      startY = y - 40;
    }
    int col = 0;
    int row = 0;

    for (int i = 0; i < meals.size(); i++) {
      Meal m = meals.get(i);
      m.x = startX + col * gap;
      m.y = startY + row * gap;

      col = col + 1;
      if (col == perRow) {
        col = 0;
        row = row + 1;
      }
    }
  }

  void display() {
    // the plate
    stroke(185, 180, 170);
    strokeWeight(1);
    fill(246, 243, 236);
    ellipse(x, y, radius * 2, radius * 2);
    noStroke();
    fill(253, 251, 247);
    ellipse(x, y, radius * 1.65, radius * 1.65);

    // the dots
    for (int i = 0; i < meals.size(); i++) {
      Meal m = meals.get(i);
      m.display();
    }

    // the label
    fill(0);
    textAlign(CENTER);
    textSize(14);
    text(label, x, y + radius + 18);
    textSize(13);
    text(meals.size() + " meals | £" + nf(total, 0, 2), x, y + radius + 35);
    textAlign(LEFT);
  }
}
