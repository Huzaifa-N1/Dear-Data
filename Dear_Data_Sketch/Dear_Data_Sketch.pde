//I used comments primarily to help me understand the function and purpose of each line whilst, as coding quite literally feels like learning another language, therefore having normal English makes it clearer.
//Image credits: https://getdrawings.com/get-drawing#ocean-sunset-drawing-65.jpg
//SCAMPER: Substitute, Combine, Adapt
//I substituted traditional data visualisation such as bars and charts to use stars as a metaphor for journeys
//I combined the split of my journey data with the split of my image, maintaining a theme of duality and day/night
//I adapted the irregularity of man-made letters or postcards with the random deviations in the x-axis, as if each star were drawn by hand
class Star { //create class Star
  float x; //horizontal position
  float y; //vertical position
  float size; //size of star
  color c; //star colour
  Star(float xPos, float yPos, float s, color col) { // parameters for star
    x = xPos;
    y = yPos;
    size = s;
    c = col;
  }
  void display() {
    noStroke();
    fill(c);
    ellipse(x, y, size, size);
  }
}

PImage sunset; //sunset image
Table dataTable; //CSV containing train journeys
float horizonY; //midpoint of the image where horizon is cutoff - I want this as a seperator for my outbound and return journeys to maintain a day/night theme

Star[] stars = new Star[160]; // 20 Days * 2 Journeys (Outbound/Return) * 4 Data Points = 160 Stars MAX
int starCount = 0; // Manual counter: "How many slots in the array are actually filled?"

void setup() {
  size(500, 700); // canvas size
  horizonY = height * 0.4; // 280.0 = 420 vertical space on sea as picture is not perfectly split into two

  
  sunset = loadImage("ocean-sunset-drawing-65.jpg"); // Sunset image will be the background
  
  
  dataTable = loadTable("Dear_Data_Train_Data.csv"); 

  //DEBUG: Checking table has loaded in console
  println("Total Rows in CSV (inc headers/blanks): " + dataTable.getRowCount());
  println("Columns: " + dataTable.getColumnCount());

  // My data starts at row 2 (Row 0=Merged Header, Row 1=Column Names, Row 2=Mon 12 Oct)
  // Ends at row 21 (Fri 06 Nov)
  // Loop i = 2 to 21 inclusive.  
  for (int i = 2; i <= 21; i++) { 
    TableRow row = dataTable.getRow(i);
    // Skip if row is empty to prevent unexpected crashes
    if (row.getString(0).equals("")) continue; 

    // Indices: 0=Date, 1/6=Seat, 2/7=Initial Passengers, 3/8=Peak Passengers, 4/9=Remaining Passengers, 5=Blank
    float[] outwardVals = {
      row.getFloat(1), // Seat Type (can only be 2 or 4)
      row.getFloat(2), // Initial Passengers
      row.getFloat(3), // Peak Passengers
      row.getFloat(4)  // Remaining Passengers
    };

    //Same concept but for return journeys
    float[] returnVals = {
      row.getFloat(6), 
      row.getFloat(7), 
      row.getFloat(8), 
      row.getFloat(9)
    };

    float dayIndex = i - 2; // (i - 2) converts CSV row index 2->0, 3->1 ... for the loop to sync i with the index
    float clusterX = map(dayIndex, 0, 19, 50, width - 50);
    float yMinOut = 20; // Sets a margin slightly away from the canvas edge
    float yMaxOut = horizonY - 20; //margin at horizon to prevent stars appearing in wrong areas
    // Data Value range = 0-4 and I will be color coding the data
    // 0=Closest Horizon, 4=Furthest from Horizon
    color[] valueColors = { // Colours inspired by Thameslink website, the railway that I use!
      color(255, 0, 144), // 0: Pink — Closest to Horizon
      color(255, 255, 255), // 1: White
      color(0, 16, 255), // 2: Navy
      color(0, 255, 27), // 3: Green
      color(255, 215, 0) // 4: Gold — Furthest from Horizon (Seat=4, Peak=4)
};

    // Loop the 4 data points for this journey
    for (int k = 0; k < 4; k++) {
      // Map Data Value -> Y Position
      // Seat(2/4), Passengers(0-4). Max is 4.
      // Map inputs 0-4 into the upper half of the canvas
      float yPos = map(outwardVals[k], 0, 4, yMaxOut, yMinOut); // Note: yMaxOut -> yMinOut flips it so HIGH value = HIGH on screen (Sky)
      
      // Random x-axis position for stars
      float xPos = clusterX + random(-12, 12);
      
      // Map value 0-4 to size 4-10
      float s = map(outwardVals[k], 0, 4, 4, 10);

      if (starCount < stars.length) { // prevents more stars than data items existing
        stars[starCount] = new Star(xPos, yPos, s, valueColors[(int)outwardVals[k]]);
        starCount++; // loop increments by 1
      }
    }

    // Margins for sea half of image
    float yMinRet = horizonY + 20;
    float yMaxRet = height - 20;
    

    for (int k = 0; k < 4; k++) {
      // Map Data Value -> Y Position
      // Map 0-4 to the water
      // Keep same rules: higher value = closer to the horizon
      float yPos = map(returnVals[k], 0, 4, yMaxRet, yMinRet); 
      
      float xPos = clusterX + random(-12, 12); // Same cluster center!
      float s = map(returnVals[k], 0, 4, 4, 10);

      if (starCount < stars.length) {
        stars[starCount] = new Star(xPos, yPos, s, valueColors[4 - (int)returnVals[k]]); // Achieves symmetry between both sides of the canvas
        starCount++;
      }
    }
  }

  // Console confirms completion and tracks stars created
  println("--- GENERATION COMPLETE ---");
  println("Stars Created: " + starCount + " / " + stars.length);
}

void draw() {
  background(0); // default background is black in case of any errors
  if (sunset != null) image(sunset, 0, 0, width, height); // Draw image if loaded
  // Horizon Line 
  stroke(255, 180); 
  strokeWeight(2);
  line(0, horizonY, width, horizonY);
  strokeWeight(1);
  noStroke();


  for (int i = 0; i < starCount; i++) { //
    stars[i].display(); // Draws all stars until array is complete (160 target)
  }
}
