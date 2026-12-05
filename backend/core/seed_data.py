"""The human-written half of the demo data.

Faker fills in phone numbers and street numbers; the places, menus, prices and
review lines live here so a seeded catalogue reads like a Damascus marketplace
instead of lorem ipsum. Everything is plain data: `seed_demo` decides what to
do with it.
"""

DEMO_PASSWORD = "Demo12345!"

# Damascus districts; every one is inside the companies' Downtown zone, and the
# coordinates feed both the address book and the courier map.
DISTRICTS = [
    {"name": "Al-Hamidiya", "lat": "33.510600", "lng": "36.293100"},
    {"name": "Bab Touma", "lat": "33.513000", "lng": "36.309000"},
    {"name": "Al-Midan", "lat": "33.500000", "lng": "36.295000"},
    {"name": "Mezzeh", "lat": "33.503000", "lng": "36.262000"},
    {"name": "Kafr Sousa", "lat": "33.495000", "lng": "36.280000"},
    {"name": "Al-Mazraa", "lat": "33.504000", "lng": "36.280000"},
    {"name": "Rukn al-Din", "lat": "33.517000", "lng": "36.296000"},
    {"name": "Bab Sharqi", "lat": "33.512000", "lng": "36.312000"},
    {"name": "Al-Salihiya", "lat": "33.520000", "lng": "36.290000"},
    {"name": "Qaboun", "lat": "33.515000", "lng": "36.320000"},
]

STREETS = [
    "Al-Hamidiya Street",
    "Boulevard Bagdad",
    "Sharia 29 Ayyar",
    "Al-Mazraa Street",
    "Sharia Thawra",
    "Al-Salihiya Street",
    "Bab Sharqi Street",
    "Sharia Al-Midan",
]

# Four storefronts, eight products each. `partners` is the contract order, so
# every delivery company gets work instead of only the first one.
STORES = [
    {
        "slug": "pizza-place",
        "code": "PIZ",
        "name": "Pizza Place",
        "owner": ("owner@pizza.example", "Pizza Owner"),
        "description": "Wood-fired pizza from a stone oven in Al-Hamidiya.",
        "phone": "+963900000010",
        "address_text": "Al-Hamidiya Street 12, Damascus",
        "lat": "33.510600",
        "lng": "36.293100",
        "partners": ["fast-lane", "damascus-swift"],
        "categories": [
            {
                "name": "Pizza",
                "products": [
                    {
                        "name": "Margherita",
                        "price": "12000.00",
                        "stock": 80,
                        "description": "San Marzano tomato, mozzarella, fresh basil.",
                    },
                    {
                        "name": "Pepperoni",
                        "price": "15000.00",
                        "stock": 70,
                        "description": "Beef pepperoni and smoked mozzarella.",
                    },
                    {
                        "name": "Four Cheese",
                        "price": "18000.00",
                        "stock": 60,
                        "description": "Mozzarella, halloumi, blue cheese and parmesan.",
                    },
                    {
                        "name": "Vegetarian",
                        "price": "14000.00",
                        "stock": 60,
                        "description": "Peppers, olives, onion and mushroom.",
                    },
                    {
                        "name": "Garlic Bread",
                        "price": "5000.00",
                        "stock": 100,
                        "description": "Stone-oven bread with garlic butter.",
                    },
                ],
            },
            {
                "name": "Desserts",
                "products": [
                    {
                        "name": "Tiramisu",
                        "price": "9000.00",
                        "stock": 40,
                        "description": "Mascarpone, espresso and cocoa.",
                    },
                ],
            },
            {
                "name": "Drinks",
                "products": [
                    {
                        "name": "Cola",
                        "price": "3000.00",
                        "stock": 120,
                        "description": "Chilled 330 ml can.",
                    },
                    {
                        "name": "Water",
                        "price": "1500.00",
                        "stock": 150,
                        "description": "500 ml bottle.",
                    },
                ],
            },
        ],
    },
    {
        "slug": "shawarma-house",
        "code": "SHW",
        "name": "Shawarma House",
        "owner": ("owner@shawarma.example", "Omar Haddad"),
        "description": "Rotisserie shawarma and mezze, open until midnight.",
        "phone": "+963900000011",
        "address_text": "Bab Touma Square, Damascus",
        "lat": "33.513000",
        "lng": "36.309000",
        "partners": ["damascus-swift", "fast-lane"],
        "categories": [
            {
                "name": "Shawarma",
                "products": [
                    {
                        "name": "Chicken Shawarma",
                        "price": "9000.00",
                        "stock": 90,
                        "description": "Marinated chicken, toum and pickles in saj bread.",
                    },
                    {
                        "name": "Beef Shawarma",
                        "price": "12000.00",
                        "stock": 80,
                        "description": "Beef, tahini, tomato and parsley.",
                    },
                    {
                        "name": "Shawarma Plate",
                        "price": "16000.00",
                        "stock": 60,
                        "description": "Chicken shawarma with rice, salad and toum.",
                    },
                    {
                        "name": "Falafel Sandwich",
                        "price": "4000.00",
                        "stock": 120,
                        "description": "Crisp falafel, pickles and tahini.",
                    },
                    {
                        "name": "Grilled Halloumi",
                        "price": "8000.00",
                        "stock": 50,
                        "description": "Halloumi, tomato and mint.",
                    },
                ],
            },
            {
                "name": "Mezze",
                "products": [
                    {
                        "name": "Hummus",
                        "price": "6000.00",
                        "stock": 60,
                        "description": "Chickpeas, tahini, lemon and olive oil.",
                    },
                    {
                        "name": "Lentil Soup",
                        "price": "5000.00",
                        "stock": 60,
                        "description": "Red lentils with cumin and fried bread.",
                    },
                ],
            },
            {
                "name": "Drinks",
                "products": [
                    {
                        "name": "Ayran",
                        "price": "2500.00",
                        "stock": 100,
                        "description": "Chilled salted yoghurt drink.",
                    },
                ],
            },
        ],
    },
    {
        "slug": "al-nour-grill",
        "code": "NOUR",
        "name": "Al-Nour Grill",
        "owner": ("owner@nour.example", "Nour Al-Deen"),
        "description": "Charcoal grill, family portions, cooked to order.",
        "phone": "+963900000012",
        "address_text": "Al-Mazraa Street 40, Damascus",
        "lat": "33.504000",
        "lng": "36.280000",
        "partners": ["al-ameen-express", "fast-lane"],
        "categories": [
            {
                "name": "Grill",
                "products": [
                    {
                        "name": "Mixed Grill",
                        "price": "38000.00",
                        "stock": 40,
                        "description": "Kebab, shish tawook and lamb chops for two.",
                    },
                    {
                        "name": "Kebab Halabi",
                        "price": "26000.00",
                        "stock": 50,
                        "description": "Cherry kebab with parsley and pine nuts.",
                    },
                    {
                        "name": "Grilled Chicken",
                        "price": "30000.00",
                        "stock": 45,
                        "description": "Half chicken, garlic sauce and bread.",
                    },
                    {
                        "name": "Shish Tawook",
                        "price": "24000.00",
                        "stock": 50,
                        "description": "Chicken skewers with toum and pickles.",
                    },
                ],
            },
            {
                "name": "Mezze",
                "products": [
                    {
                        "name": "Fattoush",
                        "price": "8000.00",
                        "stock": 70,
                        "description": "Seasonal salad with sumac and fried bread.",
                    },
                    {
                        "name": "Hummus Beiruti",
                        "price": "7000.00",
                        "stock": 70,
                        "description": "Hummus with chilli, parsley and cumin.",
                    },
                    {
                        "name": "Arabic Bread",
                        "price": "1000.00",
                        "stock": 200,
                        "description": "Two fresh loaves from the bakery next door.",
                    },
                ],
            },
            {
                "name": "Drinks",
                "products": [
                    {
                        "name": "Arak Lemonade",
                        "price": "6000.00",
                        "stock": 60,
                        "description": "House lemonade with a splash of arak syrup.",
                    },
                ],
            },
        ],
    },
    {
        "slug": "sweets-and-coffee",
        "code": "SWT",
        "name": "Sweets & Coffee",
        "owner": ("owner@sweets.example", "Rana Kassab"),
        "description": "Levantine sweets by the tray and Arabic coffee by the cup.",
        "phone": "+963900000013",
        "address_text": "Al-Salihiya Street 8, Damascus",
        "lat": "33.520000",
        "lng": "36.290000",
        "partners": ["fast-lane", "al-ameen-express"],
        "categories": [
            {
                "name": "Sweets",
                "products": [
                    {
                        "name": "Baklava",
                        "price": "15000.00",
                        "stock": 60,
                        "description": "Pistachio baklava, half a kilo.",
                    },
                    {
                        "name": "Maamoul",
                        "price": "12000.00",
                        "stock": 60,
                        "description": "Date maamoul, half a kilo.",
                    },
                    {
                        "name": "Kunafa",
                        "price": "16000.00",
                        "stock": 50,
                        "description": "Warm kunafa with cheese and syrup.",
                    },
                    {
                        "name": "Halawet el-Jibn",
                        "price": "14000.00",
                        "stock": 50,
                        "description": "Cheese rolls with ashta and pistachio.",
                    },
                    {
                        "name": "Pistachio Cake",
                        "price": "18000.00",
                        "stock": 40,
                        "description": "Whole cake, serves six.",
                    },
                ],
            },
            {
                "name": "Drinks",
                "products": [
                    {
                        "name": "Arabic Coffee",
                        "price": "4000.00",
                        "stock": 120,
                        "description": "Cardamom coffee, served in a dallah cup.",
                    },
                    {
                        "name": "Mint Tea",
                        "price": "2500.00",
                        "stock": 120,
                        "description": "Fresh mint, black tea, no sugar.",
                    },
                    {
                        "name": "Rose Lemonade",
                        "price": "5000.00",
                        "stock": 80,
                        "description": "Rose water, lemon and crushed ice.",
                    },
                ],
            },
        ],
    },
]

COMPANIES = [
    {
        "slug": "fast-lane",
        "name": "Fast Lane Delivery",
        "owner": ("delivery@pizza.example", "Fast Lane Owner"),
        "description": "Same-day courier fleet across Damascus.",
        "phone": "+963900000031",
        "address_text": "Bab Touma, Damascus",
        "lat": "33.513000",
        "lng": "36.309000",
        "zones": [
            {
                "name": "Downtown",
                "radius_km": "12.00",
                "fee": "5000.00",
                "min_order_total": "15000.00",
                "eta_minutes": 30,
            },
            {
                "name": "Greater Damascus",
                "radius_km": "25.00",
                "fee": "9000.00",
                "min_order_total": "25000.00",
                "eta_minutes": 55,
            },
        ],
    },
    {
        "slug": "damascus-swift",
        "name": "Damascus Swift",
        "owner": ("owner@swift.example", "Samer Khoury"),
        "description": "Night-time deliveries and bulk catering runs.",
        "phone": "+963900000032",
        "address_text": "Al-Midan, Damascus",
        "lat": "33.500000",
        "lng": "36.295000",
        "zones": [
            {
                "name": "City Centre",
                "radius_km": "10.00",
                "fee": "4500.00",
                "min_order_total": "15000.00",
                "eta_minutes": 25,
            },
            {
                "name": "Damascus and suburbs",
                "radius_km": "22.00",
                "fee": "8000.00",
                "min_order_total": "25000.00",
                "eta_minutes": 50,
            },
        ],
    },
    {
        "slug": "al-ameen-express",
        "name": "Al-Ameen Express",
        "owner": ("owner@ameen.example", "Ammar Sabbagh"),
        "description": "Cold-chain vans for sweets, dairy and catering.",
        "phone": "+963900000033",
        "address_text": "Al-Mazraa, Damascus",
        "lat": "33.504000",
        "lng": "36.280000",
        "zones": [
            {
                "name": "West Damascus",
                "radius_km": "14.00",
                "fee": "6000.00",
                "min_order_total": "20000.00",
                "eta_minutes": 35,
            }
        ],
    },
]

COURIERS = [
    {
        "company": "fast-lane",
        "email": "courier@pizza.example",
        "full_name": "Courier One",
        "phone": "+963900000020",
        "vehicle": "motorcycle",
        "plate": "DM-1042",
    },
    {
        "company": "fast-lane",
        "email": "courier2@fastlane.example",
        "full_name": "Ghassan Ali",
        "phone": "+963900000021",
        "vehicle": "motorcycle",
        "plate": "DM-2871",
    },
    {
        "company": "damascus-swift",
        "email": "courier@swift.example",
        "full_name": "Fadi Mansour",
        "phone": "+963900000022",
        "vehicle": "car",
        "plate": "DM-5510",
    },
    {
        "company": "damascus-swift",
        "email": "courier2@swift.example",
        "full_name": "Layla Ibrahim",
        "phone": "+963900000023",
        "vehicle": "motorcycle",
        "plate": "DM-6634",
    },
    {
        "company": "al-ameen-express",
        "email": "courier@ameen.example",
        "full_name": "Bassel Nasser",
        "phone": "+963900000024",
        "vehicle": "car",
        "plate": "DM-7781",
    },
    {
        "company": "al-ameen-express",
        "email": "courier2@ameen.example",
        "full_name": "Hadi Youssef",
        "phone": "+963900000025",
        "vehicle": "motorcycle",
        "plate": "DM-8890",
    },
]

# The two fixed demo accounts keep their original addresses; these are added on
# top so the customer list, review wall and analytics have volume.
CUSTOMERS = [
    ("customer3@example.com", "Yara Khoury"),
    ("customer4@example.com", "Basel Hamdan"),
    ("customer5@example.com", "Rima Abboud"),
    ("customer6@example.com", "Khaled Deeb"),
    ("customer7@example.com", "Nour Al-Sayed"),
    ("customer8@example.com", "Tarek Hallab"),
    ("customer9@example.com", "Hala Shami"),
    ("customer10@example.com", "Samir Farah"),
    ("customer11@example.com", "Dima Nassar"),
    ("customer12@example.com", "Waleed Barakat"),
    ("customer13@example.com", "Lina Sabbagh"),
    ("customer14@example.com", "Firas Kahale"),
    ("customer15@example.com", "Maya Antoun"),
    ("customer16@example.com", "Ziad Rifai"),
    ("customer17@example.com", "Rana Ghanem"),
    ("customer18@example.com", "Amer Kayyali"),
    ("customer19@example.com", "Suha Mardini"),
    ("customer20@example.com", "Nabil Tlass"),
    ("customer21@example.com", "Ghada Almasri"),
    ("customer22@example.com", "Mazen Shurbaji"),
    ("customer23@example.com", "Rita Chammas"),
    ("customer24@example.com", "Hassan Ballout"),
    ("customer25@example.com", "Salam Ayoub"),
    ("customer26@example.com", "Anas Darwish"),
    ("customer27@example.com", "Rasha Itani"),
    ("customer28@example.com", "Kamal Zaher"),
    ("customer29@example.com", "Dana Hurani"),
    ("customer30@example.com", "Imad Saker"),
]

REVIEW_COMMENTS = [
    "Arrived hot and exactly on time.",
    "The crust was perfect; will order again.",
    "Portions are generous for the price.",
    "Courier called before arriving, very polite.",
    "Good food, but the packaging leaked a little.",
    "Ordered late at night and it still came in forty minutes.",
    "Fresh ingredients, you can taste the difference.",
    "Slightly cold by the time it reached Mezzeh.",
    "Best shawarma in the neighbourhood, honestly.",
    "The sweets were packed beautifully.",
    "Would recommend to anyone in Damascus.",
]

STORE_REPLIES = [
    "Thank you for the kind words, see you next order!",
    "Sorry about the delay; we added a second oven this week.",
    "Glad you liked it. The winter menu lands next week.",
    "Thanks for flagging the packaging, we switched suppliers.",
    "Appreciate the feedback, we passed it to the kitchen.",
]

CANCELLED_REASONS = [
    "Customer changed their mind.",
    "An item ran out before preparation.",
    "The address could not be reached.",
    "Customer asked to cancel after a long wait.",
]

ORDER_NOTES = [
    "",
    "",
    "",
    "Please call when you arrive.",
    "Leave it at the door, thank you.",
    "Extra napkins if possible.",
]
