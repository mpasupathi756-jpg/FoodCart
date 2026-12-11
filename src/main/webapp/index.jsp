<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="com.foodcart.model.Restaurant" %>
<%@ page import="com.foodcart.model.FoodItem" %>
<%@ page import="com.foodcart.model.Category" %>
<%@ page import="com.foodcart.model.Nutrition" %>
<%@ page import="com.foodcart.dao.RestaurantDAO" %>
<%@ page import="com.foodcart.dao.impl.RestaurantDAOImpl" %>
<%@ page import="com.foodcart.dao.FoodItemDAO" %>
<%@ page import="com.foodcart.dao.impl.FoodItemDAOImpl" %>
<%@ page import="com.foodcart.dao.CategoryDAO" %>
<%@ page import="com.foodcart.dao.impl.CategoryDAOImpl" %>
<%@ page import="com.foodcart.dao.NutritionDAO" %>
<%@ page import="com.foodcart.dao.impl.NutritionDAOImpl" %>
<%@ page import="com.foodcart.service.CartService" %>
<%@ page import="com.foodcart.service.impl.CartServiceImpl" %>
<%
    RestaurantDAO restaurantDAO = new RestaurantDAOImpl();
    FoodItemDAO foodItemDAO = new FoodItemDAOImpl();
    CategoryDAO categoryDAO = new CategoryDAOImpl();
    NutritionDAO nutritionDAO = new NutritionDAOImpl();
    CartService cartService = new CartServiceImpl();

    List<Restaurant> restaurants = restaurantDAO.findAll();
    Map<Integer, Restaurant> restaurantMap = new HashMap<>();
    if (restaurants != null) {
        for (Restaurant r : restaurants) {
            restaurantMap.put(r.getId(), r);
        }
    }
    List<FoodItem> foodItems = foodItemDAO.findAll();
    Map<Integer, Nutrition> nutritionByFoodId = nutritionDAO.findByFoodIds(
        foodItems != null ? foodItems.stream().map(FoodItem::getId).toList() : List.of()
    );
    List<Category> categories = categoryDAO.findAll();
    Map<Integer, String> categoryMap = new HashMap<>();
    for (Category c : categories) {
        categoryMap.put(c.getId(), c.getName());
    }

    Integer currentUserId = (Integer) session.getAttribute("userId");
    int cartCount = 0;
    if (currentUserId != null) {
        try {
            var items = cartService.getCartItems(currentUserId);
            cartCount = items != null ? items.stream().mapToInt(it -> it.getQuantity()).sum() : 0;
        } catch (Exception ignored) {}
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>FoodCart — Delicious Food Delivered Fresh to Your Door</title>
    <meta name="description" content="Order delicious gourmet meals, artisan pizzas, ramen, burgers, tacos, authentic curries, and desserts with lightning fast delivery on FoodCart.">
    <!-- Immediate theme setter -->
    <script>
        (function() {
            var theme = localStorage.getItem('foodcart_theme') || 'light';
            if (theme === 'dark') {
                document.documentElement.setAttribute('data-theme', 'dark');
            }
        })();
    </script>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/foodcart.css">
    <link rel="preconnect" href="https://images.unsplash.com">
    <link rel="preconnect" href="https://cdnjs.cloudflare.com">
    <link rel="preload" as="image" fetchpriority="high" href="https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=800&auto=format&fit=crop&q=80">
    <link rel="preload" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" as="style" onload="this.onload=null;this.rel='stylesheet'">
    <noscript><link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css"></noscript>
</head>
<body>

    <!-- TOP FLOATING NAVBAR (Dark Navy, Reference Matching) -->
    <header class="fc-header">
        <div class="fc-header-inner">
            <a href="${pageContext.request.contextPath}/" class="fc-logo">
                <div class="fc-logo-badge">
                    <i class="fa-solid fa-utensils"></i>
                </div>
                <span>Food<span class="fc-logo-text">Cart</span></span>
            </a>

            <!-- Real-Time Synced Search Bar -->
            <div class="fc-search-wrapper">
                <i class="fa-solid fa-magnifying-glass fc-search-icon"></i>
                <input type="text" id="topSearchInput" class="fc-search-input" placeholder="Search dishes, restaurants or cuisines..." autocomplete="off">
                <button type="button" id="topSearchClear" class="fc-search-clear" title="Clear search"><i class="fa-solid fa-xmark"></i></button>
            </div>

            <!-- Location Selector Dropdown -->
            <div class="fc-location-dropdown-wrap">
                <button type="button" class="fc-location-pill" id="locationDropdownBtn" title="Choose Delivery Location">
                    <i class="fa-solid fa-location-dot"></i>
                    <span id="selectedLocLabel">Bangalore</span>
                    <i class="fa-solid fa-chevron-down"></i>
                </button>
                <div class="fc-location-menu" id="locationDropdownMenu">
                    <div class="fc-loc-item active" data-location="ALL"><i class="fa-solid fa-city"></i> All Bangalore</div>
                    <div class="fc-loc-item" data-location="indiranagar"><i class="fa-solid fa-location-dot"></i> Indiranagar</div>
                    <div class="fc-loc-item" data-location="koramangala"><i class="fa-solid fa-location-dot"></i> Koramangala</div>
                    <div class="fc-loc-item" data-location="whitefield"><i class="fa-solid fa-location-dot"></i> Whitefield</div>
                    <div class="fc-loc-item" data-location="hsr"><i class="fa-solid fa-location-dot"></i> HSR Layout</div>
                    <div class="fc-loc-item" data-location="mg road"><i class="fa-solid fa-location-dot"></i> MG Road / Central</div>
                </div>
            </div>

            <!-- Navigation Actions -->
            <div class="fc-nav-actions">
                <a href="${pageContext.request.contextPath}/register?role=RESTAURANT" class="fc-btn fc-btn-ghost">
                    <i class="fa-solid fa-user-tie" style="color: var(--primary);"></i>
                    <span>Partner with Us</span>
                </a>

                <% if (session.getAttribute("userName") != null) { %>
                    <a href="${pageContext.request.contextPath}/<%= session.getAttribute("role").toString().toLowerCase() %>/dashboard.jsp" class="fc-btn fc-btn-ghost">
                        <i class="fa-regular fa-user" style="color: var(--primary);"></i>
                        <strong><%= session.getAttribute("userName") %></strong>
                    </a>
                    <a href="${pageContext.request.contextPath}/customer/cart" class="fc-btn fc-btn-cart">
                        <i class="fa-solid fa-cart-shopping"></i>
                        <span>Cart</span>
                        <span class="fc-cart-badge" id="cartCountBadge"><%= cartCount %></span>
                    </a>
                    <form action="${pageContext.request.contextPath}/logout" method="POST" style="margin: 0;">
                        <button type="submit" class="fc-btn fc-btn-ghost" style="cursor: pointer;" title="Log out">
                            <i class="fa-solid fa-arrow-right-from-bracket"></i>
                        </button>
                    </form>
                <% } else { %>
                    <a href="${pageContext.request.contextPath}/login.jsp" class="fc-btn fc-btn-link">Login</a>
                    <a href="${pageContext.request.contextPath}/register.jsp" class="fc-btn fc-btn-primary">Sign Up</a>
                    <a href="${pageContext.request.contextPath}/customer/cart" class="fc-btn fc-btn-cart">
                        <i class="fa-solid fa-cart-shopping"></i>
                        <span>Cart</span>
                        <span class="fc-cart-badge"><%= cartCount %></span>
                    </a>
                <% } %>
            </div>
        </div>
    </header>

    <!-- ALERTS / NOTICES -->
    <% if (request.getParameter("error") != null) { %>
        <div style="max-width: 1320px; margin: 16px auto 0; padding: 0 24px;">
            <div style="background: #FEF2F2; color: #991B1B; border: 1px solid #F87171; padding: 12px 18px; border-radius: var(--radius-md); font-size: 14px; font-weight: 600; display: flex; align-items: center; gap: 10px;">
                <i class="fa-solid fa-triangle-exclamation"></i> <%= request.getParameter("error") %>
            </div>
        </div>
    <% } %>
    <% if (request.getParameter("success") != null) { %>
        <div style="max-width: 1320px; margin: 16px auto 0; padding: 0 24px;">
            <div style="background: #ECFDF5; color: #065F46; border: 1px solid #34D399; padding: 12px 18px; border-radius: var(--radius-md); font-size: 14px; font-weight: 600; display: flex; align-items: center; gap: 10px;">
                <i class="fa-solid fa-circle-check"></i> <%= request.getParameter("success") %>
            </div>
        </div>
    <% } %>

    <!-- HERO SECTION (Reference Visual & Layout) -->
    <section class="fc-hero">
        <div class="fc-hero-container">
            <div>
                <span class="fc-hero-tagline">GOOD FOOD, HAPPY MOOD</span>
                <h1 class="fc-hero-title">
                    Delicious Food <br>
                    <span class="fc-hero-highlight">Delivered</span> to You
                </h1>
                <p class="fc-hero-subtitle">
                    Explore top restaurants, amazing offers and your favorite cuisines — all in one place.
                </p>

                <!-- Hero Search Bar with Search CTA -->
                <div class="fc-hero-search-box">
                    <i class="fa-solid fa-magnifying-glass"></i>
                    <input type="text" id="heroSearchInput" placeholder="Search for biryani, pizza, burgers..." autocomplete="off">
                    <button type="button" id="heroSearchBtn">Search</button>
                </div>

                <!-- Statistics -->
                <div class="fc-hero-stats">
                    <div class="fc-stat-item">
                        <div class="fc-stat-icon"><i class="fa-solid fa-users"></i></div>
                        <div class="fc-stat-text">
                            <h4><%= restaurants != null ? restaurants.size() : 0 %>+</h4>
                            <p>Restaurants</p>
                        </div>
                    </div>
                    <div class="fc-stat-item">
                        <div class="fc-stat-icon"><i class="fa-regular fa-clock"></i></div>
                        <div class="fc-stat-text">
                            <h4>25 mins</h4>
                            <p>Average Delivery</p>
                        </div>
                    </div>
                    <div class="fc-stat-item">
                        <div class="fc-stat-icon"><i class="fa-solid fa-star" style="color: var(--star-gold);"></i></div>
                        <div class="fc-stat-text">
                            <h4>4.9 ★</h4>
                            <p>Customer Rating</p>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Hero Visual (Special Biryani Platter + Badges) -->
            <div class="fc-hero-visual">
                <div class="fc-hero-img-card">
                    <div class="fc-hero-script-tag">
                        Special Biryani
                        <span class="arrow-curl">⤷</span>
                    </div>
                    <div class="fc-hero-promo-badge">
                        <small>UP TO</small>
                        30% OFF
                    </div>
                    <img src="https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=800&auto=format&fit=crop&q=80" class="fc-hero-dish-img" alt="Special Gourmet Royal Biryani" width="800" height="800" fetchpriority="high">
                </div>
            </div>
        </div>
    </section>

    <!-- CATEGORIES PILLS SECTION -->
    <section class="fc-categories-section">
        <div class="fc-categories-container">
            <div class="fc-categories-pills" id="categoryChips">
                <button type="button" class="fc-pill-btn active" data-category="ALL">
                    <i class="fa-solid fa-border-all"></i> All Dishes
                </button>
                <% if (categories != null) {
                    for (Category cat : categories) {
                        String catIcon = "🍽️";
                        String cn = cat.getName().toLowerCase();
                        if (cn.contains("main")) catIcon = "🍛";
                        else if (cn.contains("biryani")) catIcon = "🍚";
                        else if (cn.contains("appetizer")) catIcon = "🍃";
                        else if (cn.contains("dessert")) catIcon = "🍰";
                        else if (cn.contains("burger")) catIcon = "🍔";
                        else if (cn.contains("pizza") || cn.contains("pasta")) catIcon = "🍕";
                        else if (cn.contains("sushi") || cn.contains("asian")) catIcon = "🍣";
                        else if (cn.contains("taco") || cn.contains("mexican")) catIcon = "🌮";
                        else if (cn.contains("beverage") || cn.contains("shake")) catIcon = "🥤";
                %>
                    <button type="button" class="fc-pill-btn" data-category="<%= cat.getName() %>">
                        <span><%= catIcon %></span> <%= cat.getName() %>
                    </button>
                <%  }
                   } %>
            </div>
        </div>
    </section>

    <!-- FILTER & CONTROLS BAR (Map View, Price Range, Sort, Veg Only) -->
    <section class="fc-filter-section" id="filterBar">
        <div class="fc-filter-container">
            <div class="fc-filter-left">
                <button type="button" class="fc-map-btn" id="mapViewBtn" title="Toggle Interactive Food District Map">
                    <i class="fa-solid fa-map-location-dot"></i> Map View
                </button>

                <!-- Working Pricing Filtration -->
                <select class="fc-select-sort" id="priceRangeSelect" title="Filter by Price Range">
                    <option value="ALL">Price: All Ranges</option>
                    <option value="UNDER_300">Under ₹300</option>
                    <option value="300_TO_600">₹300 - ₹600</option>
                    <option value="ABOVE_600">Above ₹600</option>
                </select>

                <!-- Sort By Select -->
                <select class="fc-select-sort" id="sortSelect" title="Sort Dishes">
                    <option value="default">Sort by: Recommended</option>
                    <option value="price-asc">Price: Low to High</option>
                    <option value="price-desc">Price: High to Low</option>
                    <option value="rating-desc">Rating: High to Low</option>
                    <option value="name-asc">Alphabetical: A-Z</option>
                </select>

                <!-- Veg Only Toggle -->
                <button type="button" class="fc-toggle-btn" id="vegFilterToggle">
                    <span class="fc-diet-icon veg"></span>
                    <span>Veg Only</span>
                </button>
            </div>

            <div class="fc-filter-right" style="display: flex; align-items: center; gap: 10px;">
                <span class="fc-active-filter-badge" id="activeLocationBadge" style="display: none;">
                    <i class="fa-solid fa-location-dot"></i> <span id="activeLocationText"></span>
                    <i class="fa-solid fa-xmark fc-badge-clear" id="clearLocationFilter" title="Reset location"></i>
                </span>
                <span class="fc-active-filter-badge" id="activePriceBadge" style="display: none;">
                    <i class="fa-solid fa-tag"></i> <span id="activePriceText"></span>
                    <i class="fa-solid fa-xmark fc-badge-clear" id="clearPriceFilter" title="Reset price"></i>
                </span>
            </div>
        </div>
    </section>

    <!-- MAIN APP CONTENT -->
    <main class="fc-main-container">

        <!-- PARTNER RESTAURANTS SECTION -->
        <section id="restaurantsSection" style="margin-bottom: 48px;">
            <div class="fc-section-header">
                <div>
                    <h2 class="fc-section-title">Partner <span class="fc-title-orange">Restaurants</span></h2>
                    <p class="fc-section-desc">Handpicked kitchens with top culinary hygiene, ratings & fast delivery</p>
                </div>
                <a href="#restaurantsSection" class="fc-btn-view-all">View All Restaurants <i class="fa-solid fa-arrow-right"></i></a>
            </div>

            <div class="fc-restaurants-grid" id="restaurantsGrid">
                <% if (restaurants != null && !restaurants.isEmpty()) {
                    int rIdx = 0;
                    for (Restaurant r : restaurants) { 
                        rIdx++;
                        String restImg = (r.getImage() != null && !r.getImage().trim().isEmpty())
                            ? r.getImage()
                            : "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=700&auto=format&fit=crop&q=80";
                        String discount = (rIdx % 2 == 0) ? "20% OFF UP TO &#8377;85" : "30% OFF UP TO &#8377;85";
                        String rating = (r.getId() != null && r.getId() == 2) ? "4.6 ★" : "4.8 ★";
                %>
                        <div class="fc-restaurant-card" 
                             data-restaurant-name="<%= r.getRestaurantName().toLowerCase() %>"
                             data-restaurant-id="<%= r.getId() %>"
                             data-restaurant-location="<%= r.getAddress() != null ? r.getAddress().toLowerCase() : "bangalore" %>"
                             onclick="filterByRestaurant('<%= r.getRestaurantName().replace("'", "\\'") %>')">
                            <div class="fc-restaurant-img-wrap">
                                <img src="<%= restImg %>" alt="<%= r.getRestaurantName() %>" loading="lazy" decoding="async" width="700" height="460">
                                <div class="fc-badge-offer"><%= discount %></div>
                                <button type="button" class="fc-heart-btn" title="Add to favorites" onclick="event.stopPropagation(); this.classList.toggle('active');">
                                    <i class="fa-regular fa-heart"></i>
                                </button>
                                <div class="fc-badge-delivery">
                                    <i class="fa-regular fa-clock"></i> 20–30 mins
                                </div>
                            </div>
                            <div class="fc-restaurant-body">
                                <div class="fc-restaurant-top">
                                    <h3 class="fc-restaurant-name"><%= r.getRestaurantName() %></h3>
                                    <span class="fc-rating-badge"><%= rating %></span>
                                </div>
                                <p class="fc-restaurant-cuisine"><%= r.getDescription() != null ? r.getDescription() : "Authentic Kitchen & Gourmet Specialties" %></p>
                                <div class="fc-restaurant-footer">
                                    <span class="fc-loc-text">
                                        <i class="fa-solid fa-location-dot"></i>
                                        <%= r.getAddress() != null ? r.getAddress() : "123 Curry Ave, Bangalore" %>
                                    </span>
                                    <span>Mid-range • Featured</span>
                                </div>
                            </div>
                        </div>
                <%  }
                   } else { %>
                        <div class="fc-restaurant-card" data-restaurant-name="spice hub">
                            <div class="fc-restaurant-img-wrap">
                                <img src="https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=700&auto=format&fit=crop&q=80" alt="Spice Hub">
                                <div class="fc-badge-offer">Featured</div>
                                <div class="fc-badge-delivery"><i class="fa-regular fa-clock"></i> 20-25 mins</div>
                            </div>
                            <div class="fc-restaurant-body">
                                <div class="fc-restaurant-top">
                                    <h3 class="fc-restaurant-name">Spice Hub</h3>
                                    <span class="fc-rating-badge">4.6 <i class="fa-solid fa-star" style="font-size: 10px;"></i></span>
                                </div>
                                <p class="fc-restaurant-cuisine">Authentic Indian Cuisine & Tandoori Specialties</p>
                                <div class="fc-restaurant-footer">
                                    <span>123 Curry Ave</span>
                                    <span>Mid-range</span>
                                </div>
                            </div>
                        </div>
                <% } %>
            </div>
        </section>

        <!-- DISHES CATALOG SECTION -->
        <section id="dishesSection">
            <div class="fc-section-header">
                <div>
                    <h2 class="fc-section-title">Popular Dishes & Specials</h2>
                    <p class="fc-section-desc">Freshly prepared with authentic ingredients</p>
                </div>
                <span class="fc-results-count" id="resultsCountBadge">Showing <%= foodItems != null ? foodItems.size() : 0 %> dishes</span>
            </div>

            <!-- Dishes Grid -->
            <div class="fc-dishes-grid" id="dishesGrid">
                <% if (foodItems != null && !foodItems.isEmpty()) {
                    for (FoodItem item : foodItems) {
                        String nameLower = item.getName().toLowerCase();
                        boolean isVeg = nameLower.contains("paneer") || 
                                        nameLower.contains("samosa") || 
                                        nameLower.contains("jamun") ||
                                        nameLower.contains("veg") ||
                                        nameLower.contains("dal") ||
                                        nameLower.contains("margherita") ||
                                        nameLower.contains("bruschetta") ||
                                        nameLower.contains("mochi") ||
                                        nameLower.contains("fettuccine") ||
                                        nameLower.contains("quesadilla") ||
                                        nameLower.contains("guacamole") ||
                                        nameLower.contains("churros") ||
                                        nameLower.contains("cheesecake") ||
                                        nameLower.contains("croissant") ||
                                        nameLower.contains("shake") ||
                                        nameLower.contains("coffee") ||
                                        nameLower.contains("naan") ||
                                        nameLower.contains("tofu") ||
                                        nameLower.contains("lava cake");

                        if (nameLower.contains("chicken") || nameLower.contains("tikka") || 
                            nameLower.contains("pork") || nameLower.contains("beef") || 
                            nameLower.contains("salmon") || nameLower.contains("pepperoni") || 
                            nameLower.contains("bacon") || nameLower.contains("fish") || 
                            nameLower.contains("birria") || nameLower.contains("chashu") || 
                            nameLower.contains("gyoza") || nameLower.contains("wings")) {
                            isVeg = false;
                        }

                        Nutrition nut = nutritionByFoodId.get(item.getId());
                        String categoryTag = categoryMap.getOrDefault(item.getCategoryId(), "Main Course");
                        String itemImg = (item.getImage() != null && !item.getImage().trim().isEmpty())
                            ? item.getImage()
                            : "https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=300";
                        Restaurant dishRest = restaurantMap.get(item.getRestaurantId());
                        String restLoc = dishRest != null && dishRest.getAddress() != null ? dishRest.getAddress().toLowerCase() : "bangalore";
                        String restName = dishRest != null ? dishRest.getRestaurantName().toLowerCase() : "";
                        String restaurantRating = (dishRest != null && dishRest.getId() != null && dishRest.getId() == 2) ? "4.6" : "4.8";
                %>
                    <div class="fc-dish-card" 
                         data-dish-name="<%= item.getName().toLowerCase() %>"
                         data-dish-desc="<%= item.getDescription() != null ? item.getDescription().toLowerCase() : "" %>"
                         data-category="<%= categoryTag %>"
                         data-restaurant-id="<%= item.getRestaurantId() %>"
                         data-restaurant-loc="<%= restLoc %>"
                         data-restaurant-name="<%= restName %>"
                         data-is-veg="<%= isVeg %>"
                         data-rating="<%= restaurantRating %>"
                         data-price="<%= item.getPrice() %>">
                        
                        <div class="fc-dish-info">
                            <div class="fc-diet-icon <%= isVeg ? "veg" : "non-veg" %>" title="<%= isVeg ? "Pure Vegetarian" : "Non-Vegetarian" %>"></div>
                            
                            <h3 class="fc-dish-title"><%= item.getName() %></h3>
                            <div class="fc-dish-price">₹<%= item.getPrice() %></div>
                            
                            <p class="fc-dish-desc"><%= item.getDescription() != null ? item.getDescription() : "Fresh ingredients prepared by master chefs." %></p>
                            
                            <% if (nut != null) { %>
                                <div class="fc-nutrition-chip">
                                    <i class="fa-solid fa-fire" style="color: #F59E0B;"></i>
                                    <span><%= nut.getCalories() %> kcal</span>
                                    <span>• <%= nut.getProtein() %>g Protein</span>
                                </div>
                            <% } %>
                        </div>

                        <div class="fc-dish-action">
                            <img src="<%= itemImg %>" class="fc-dish-thumb" alt="<%= item.getName() %>" loading="lazy" decoding="async" width="104" height="104">
                            <% if (Boolean.TRUE.equals(item.getAvailable())) { %>
                                <form action="${pageContext.request.contextPath}/customer/cart/add" method="POST" style="margin: 0; width: 100%; display: flex; justify-content: center;">
                                    <input type="hidden" name="foodId" value="<%= item.getId() %>">
                                    <input type="hidden" name="quantity" value="1">
                                    <button type="submit" class="fc-add-btn">ADD +</button>
                                </form>
                            <% } else { %>
                                <button type="button" class="fc-add-btn" disabled style="opacity: .55; cursor: not-allowed;">SOLD OUT</button>
                            <% } %>
                        </div>
                    </div>
                <%  }
                   } else { %>
                        <div class="fc-empty-state">
                            <div class="fc-empty-icon"><i class="fa-solid fa-box-open"></i></div>
                            <h3>No dishes available right now</h3>
                            <p>Please check back later or check the restaurant portal.</p>
                        </div>
                <% } %>

                <!-- Interactive JavaScript Empty State when Search Query has 0 results -->
                <div class="fc-empty-state" id="noSearchResults" style="display: none;">
                    <div class="fc-empty-icon"><i class="fa-solid fa-magnifying-glass"></i></div>
                    <h3>No matching dishes found</h3>
                    <p id="noResultsText">Try checking your spelling or using different keywords like "Biryani", "Tikka", or "Samosa".</p>
                    <button type="button" class="fc-btn fc-btn-primary" onclick="resetAllFilters()">Reset All Filters</button>
                </div>
            </div>
        </section>

    </main>

    <!-- FOOTER -->
    <footer class="fc-footer">
        <div class="fc-footer-inner">
            <div class="fc-footer-grid">
                <div class="fc-footer-brand">
                    <h3>
                        <div class="fc-logo-badge" style="width: 32px; height: 32px; font-size: 14px;">
                            <i class="fa-solid fa-fire-burner"></i>
                        </div>
                        FoodCart
                    </h3>
                    <p>Delivering gourmet cuisine and freshly prepared dishes from top-rated kitchens directly to your doorstep with guaranteed fast delivery.</p>
                </div>

                <div class="fc-footer-col">
                    <h4>Quick Links</h4>
                    <ul>
                        <li><a href="${pageContext.request.contextPath}/">Home & Menu</a></li>
                        <li><a href="${pageContext.request.contextPath}/customer/cart">View Cart</a></li>
                        <li><a href="${pageContext.request.contextPath}/customer/orders">Track Orders</a></li>
                        <li><a href="${pageContext.request.contextPath}/test-db">System Diagnostics</a></li>
                    </ul>
                </div>

                <div class="fc-footer-col">
                    <h4>For Partners</h4>
                    <ul>
                        <li><a href="${pageContext.request.contextPath}/register?role=RESTAURANT">Partner Restaurant Signup</a></li>
                        <li><a href="${pageContext.request.contextPath}/restaurant/dashboard.jsp">Restaurant Portal</a></li>
                        <li><a href="${pageContext.request.contextPath}/admin/dashboard.jsp">Administrator Hub</a></li>
                    </ul>
                </div>

                <div class="fc-footer-col">
                    <h4>Safety & Trust</h4>
                    <ul>
                        <li><a href="#">100% Hygiene Check</a></li>
                        <li><a href="#">Contactless Delivery</a></li>
                        <li><a href="#">Terms of Service</a></li>
                        <li><a href="#">Privacy Policy</a></li>
                    </ul>
                </div>
            </div>

            <div class="fc-footer-bottom">
                <span>© 2026 FoodCart Platform. Engineered with Jakarta Servlets & MySQL. All rights reserved.</span>
                <span>Crafted with ❤️ for Food Lovers</span>
            </div>
        </div>
    </footer>

    <!-- INTERACTIVE MAP VIEW MODAL -->
    <div class="fc-modal-overlay" id="mapModalOverlay">
        <div class="fc-modal-dialog">
            <div class="fc-modal-header">
                <div class="fc-modal-title">
                    <i class="fa-solid fa-map-location-dot" style="color: var(--primary);"></i>
                    <span>Bangalore Food District Map</span>
                </div>
                <button type="button" class="fc-modal-close" id="closeMapModal" title="Close Map"><i class="fa-solid fa-xmark"></i></button>
            </div>
            <div class="fc-modal-body">
                <div class="fc-map-visual">
                    <div class="fc-map-visual-header">
                        <div>
                            <span style="font-size: 11px; text-transform: uppercase; letter-spacing: 1px; color: var(--primary); font-weight: 700;">Live Kitchen Geofence</span>
                            <h3 style="font-size: 18px; font-weight: 800; color: white;"><%= restaurants != null ? restaurants.size() : 0 %> Partner Kitchens Serving Your Area</h3>
                        </div>
                        <span style="background: rgba(22, 179, 100, 0.2); color: #34D399; padding: 4px 12px; border-radius: var(--radius-full); font-size: 12px; font-weight: 700;">
                            ● All Kitchens Open Now
                        </span>
                    </div>

                    <div class="fc-map-grid">
                        <% if (restaurants != null) {
                            for (Restaurant r : restaurants) { 
                                String locShort = r.getAddress() != null ? r.getAddress() : "Bangalore";
                        %>
                            <div class="fc-map-node" onclick="selectMapRestaurant('<%= r.getRestaurantName().replace("'", "\\'") %>')">
                                <div class="fc-map-node-title">
                                    <span><%= r.getRestaurantName() %></span>
                                    <span style="color: #F59E0B; font-size: 12px;">4.8 ★</span>
                                </div>
                                <div class="fc-map-node-loc">
                                    <i class="fa-solid fa-location-dot" style="color: var(--primary);"></i>
                                    <span><%= locShort %></span>
                                </div>
                                <div style="margin-top: 10px; display: flex; justify-content: space-between; align-items: center; font-size: 11.5px; color: #D1D5DB;">
                                    <span>🕒 20-30 mins</span>
                                    <span style="color: var(--primary); font-weight: 700;">Explore Menu →</span>
                                </div>
                            </div>
                        <%  }
                        } %>
                    </div>
                </div>
                <p style="font-size: 12.5px; color: var(--muted); text-align: center; margin: 0;">
                    Click any kitchen node to view dishes exclusively prepared by their culinary team.
                </p>
            </div>
        </div>
    </div>

    <!-- ROBUST SEARCH & MULTI-FILTER JAVASCRIPT ENGINE -->
    <script>
        (function() {
            // Master Filter State
            let currentSearchTerm = '';
            let currentCategory = 'ALL';
            let vegOnly = false;
            let currentPriceRange = 'ALL';
            let currentLocation = 'ALL';
            let currentSort = 'default';

            // Theme Toggle Engine
            const themeToggleBtn = document.getElementById('themeToggleBtn');
            const themeToggleIcon = document.getElementById('themeToggleIcon');

            function applyTheme(isDark) {
                if (isDark) {
                    document.documentElement.setAttribute('data-theme', 'dark');
                    document.body.classList.add('dark-theme');
                    if (themeToggleIcon) {
                        themeToggleIcon.classList.remove('fa-moon');
                        themeToggleIcon.classList.add('fa-sun');
                    }
                } else {
                    document.documentElement.removeAttribute('data-theme');
                    document.body.classList.remove('dark-theme');
                    if (themeToggleIcon) {
                        themeToggleIcon.classList.remove('fa-sun');
                        themeToggleIcon.classList.add('fa-moon');
                    }
                }
            }

            const currentSavedTheme = localStorage.getItem('foodcart_theme') || 'light';
            applyTheme(currentSavedTheme === 'dark');

            if (themeToggleBtn) {
                themeToggleBtn.addEventListener('click', function() {
                    const isDark = document.documentElement.getAttribute('data-theme') === 'dark' || document.body.classList.contains('dark-theme');
                    const next = isDark ? 'light' : 'dark';
                    localStorage.setItem('foodcart_theme', next);
                    applyTheme(next === 'dark');
                });
            }

            // Map View Modal Engine
            const mapViewBtn = document.getElementById('mapViewBtn');
            const mapModalOverlay = document.getElementById('mapModalOverlay');
            const closeMapModal = document.getElementById('closeMapModal');

            if (mapViewBtn && mapModalOverlay) {
                mapViewBtn.addEventListener('click', function() {
                    mapModalOverlay.classList.add('show');
                });
            }

            if (closeMapModal && mapModalOverlay) {
                closeMapModal.addEventListener('click', function() {
                    mapModalOverlay.classList.remove('show');
                });
            }

            if (mapModalOverlay) {
                mapModalOverlay.addEventListener('click', function(e) {
                    if (e.target === mapModalOverlay) {
                        mapModalOverlay.classList.remove('show');
                    }
                });
            }

            window.selectMapRestaurant = function(restName) {
                if (mapModalOverlay) mapModalOverlay.classList.remove('show');
                filterByRestaurant(restName);
            };

            window.filterByRestaurant = function(name) {
                onSearchUpdate(name);
                const el = document.getElementById('dishesSection');
                if (el) el.scrollIntoView({ behavior: 'smooth' });
            };

            // Location Dropdown Selector Engine
            const locationDropdownBtn = document.getElementById('locationDropdownBtn');
            const locationDropdownMenu = document.getElementById('locationDropdownMenu');
            const selectedLocLabel = document.getElementById('selectedLocLabel');
            const activeLocationBadge = document.getElementById('activeLocationBadge');
            const activeLocationText = document.getElementById('activeLocationText');
            const clearLocationFilter = document.getElementById('clearLocationFilter');

            if (locationDropdownBtn && locationDropdownMenu) {
                locationDropdownBtn.addEventListener('click', function(e) {
                    e.stopPropagation();
                    locationDropdownMenu.classList.toggle('show');
                });

                document.addEventListener('click', function(e) {
                    if (!locationDropdownBtn.contains(e.target) && !locationDropdownMenu.contains(e.target)) {
                        locationDropdownMenu.classList.remove('show');
                    }
                });

                const locItems = locationDropdownMenu.querySelectorAll('.fc-loc-item');
                locItems.forEach(item => {
                    item.addEventListener('click', function() {
                        locItems.forEach(li => li.classList.remove('active'));
                        this.classList.add('active');
                        currentLocation = this.getAttribute('data-location');
                        const labelText = this.innerText.trim();
                        if (selectedLocLabel) selectedLocLabel.innerText = labelText.replace('All ', '');
                        locationDropdownMenu.classList.remove('show');

                        if (activeLocationBadge && activeLocationText) {
                            if (currentLocation !== 'ALL') {
                                activeLocationText.innerText = labelText;
                                activeLocationBadge.style.display = 'inline-flex';
                            } else {
                                activeLocationBadge.style.display = 'none';
                            }
                        }
                        applyFilters();
                    });
                });
            }

            if (clearLocationFilter) {
                clearLocationFilter.addEventListener('click', function() {
                    currentLocation = 'ALL';
                    if (selectedLocLabel) selectedLocLabel.innerText = 'Bangalore';
                    if (activeLocationBadge) activeLocationBadge.style.display = 'none';
                    if (locationDropdownMenu) {
                        locationDropdownMenu.querySelectorAll('.fc-loc-item').forEach(li => {
                            li.classList.toggle('active', li.getAttribute('data-location') === 'ALL');
                        });
                    }
                    applyFilters();
                });
            }

            // Price Range Filter Engine
            const priceRangeSelect = document.getElementById('priceRangeSelect');
            const activePriceBadge = document.getElementById('activePriceBadge');
            const activePriceText = document.getElementById('activePriceText');
            const clearPriceFilter = document.getElementById('clearPriceFilter');

            if (priceRangeSelect) {
                priceRangeSelect.addEventListener('change', function() {
                    currentPriceRange = this.value;
                    if (activePriceBadge && activePriceText) {
                        if (currentPriceRange !== 'ALL') {
                            activePriceText.innerText = priceRangeSelect.options[priceRangeSelect.selectedIndex].text;
                            activePriceBadge.style.display = 'inline-flex';
                        } else {
                            activePriceBadge.style.display = 'none';
                        }
                    }
                    applyFilters();
                });
            }

            if (clearPriceFilter) {
                clearPriceFilter.addEventListener('click', function() {
                    currentPriceRange = 'ALL';
                    if (priceRangeSelect) priceRangeSelect.value = 'ALL';
                    if (activePriceBadge) activePriceBadge.style.display = 'none';
                    applyFilters();
                });
            }

            // Search inputs
            const topSearchInput = document.getElementById('topSearchInput');
            const heroSearchInput = document.getElementById('heroSearchInput');
            const topSearchClear = document.getElementById('topSearchClear');
            const heroSearchBtn = document.getElementById('heroSearchBtn');
            const categoryChips = document.querySelectorAll('.fc-pill-btn');
            const vegFilterToggle = document.getElementById('vegFilterToggle');
            const sortSelect = document.getElementById('sortSelect');
            const resultsCountBadge = document.getElementById('resultsCountBadge');
            const noSearchResults = document.getElementById('noSearchResults');
            const noResultsText = document.getElementById('noResultsText');
            const dishesGrid = document.getElementById('dishesGrid');
            const dishCards = Array.from(document.querySelectorAll('.fc-dish-card'));
            const restCards = Array.from(document.querySelectorAll('.fc-restaurant-card'));
            const originalDishOrder = dishCards.slice();
            let searchFrame = null;

            function scheduleFilter() {
                if (searchFrame !== null) cancelAnimationFrame(searchFrame);
                searchFrame = requestAnimationFrame(function() {
                    searchFrame = null;
                    applyFilters();
                });
            }

            // Two-way synchronization between Top Navbar Search & Hero Search
            function onSearchUpdate(val) {
                currentSearchTerm = (val || '').toLowerCase().trim();
                
                if (topSearchInput && topSearchInput.value !== val) topSearchInput.value = val;
                if (heroSearchInput && heroSearchInput.value !== val) heroSearchInput.value = val;

                if (topSearchClear) topSearchClear.style.display = currentSearchTerm ? 'block' : 'none';
                scheduleFilter();
            }

            if (topSearchInput) {
                topSearchInput.addEventListener('input', function(e) {
                    onSearchUpdate(e.target.value);
                });
                topSearchInput.addEventListener('keydown', function(e) {
                    if (e.key === 'Enter') {
                        const el = document.getElementById('dishesSection');
                        if (el) el.scrollIntoView({ behavior: 'smooth' });
                    }
                });
            }

            if (heroSearchInput) {
                heroSearchInput.addEventListener('input', function(e) {
                    onSearchUpdate(e.target.value);
                });
                heroSearchInput.addEventListener('keydown', function(e) {
                    if (e.key === 'Enter') {
                        const el = document.getElementById('dishesSection');
                        if (el) el.scrollIntoView({ behavior: 'smooth' });
                    }
                });
            }

            if (topSearchClear) {
                topSearchClear.addEventListener('click', function() {
                    onSearchUpdate('');
                    if (topSearchInput) topSearchInput.focus();
                });
            }

            if (heroSearchBtn) {
                heroSearchBtn.addEventListener('click', function() {
                    const el = document.getElementById('dishesSection');
                    if (el) el.scrollIntoView({ behavior: 'smooth' });
                });
            }

            // Category Chips Click
            categoryChips.forEach(btn => {
                btn.addEventListener('click', function() {
                    categoryChips.forEach(b => b.classList.remove('active'));
                    this.classList.add('active');
                    currentCategory = this.getAttribute('data-category');
                    applyFilters();
                });
            });

            // Veg Only Toggle
            if (vegFilterToggle) {
                vegFilterToggle.addEventListener('click', function() {
                    vegOnly = !vegOnly;
                    this.classList.toggle('active-veg', vegOnly);
                    applyFilters();
                });
            }

            // Sort Select
            if (sortSelect) {
                sortSelect.addEventListener('change', function() {
                    currentSort = this.value;
                    sortDishes();
                });
            }

            // Master Filter Function
            function applyFilters() {
                let visibleCount = 0;

                dishCards.forEach(card => {
                    const name = (card.getAttribute('data-dish-name') || '').toLowerCase();
                    const desc = (card.getAttribute('data-dish-desc') || '').toLowerCase();
                    const category = (card.getAttribute('data-category') || '').toLowerCase();
                    const restLoc = (card.getAttribute('data-restaurant-loc') || '').toLowerCase();
                    const restName = (card.getAttribute('data-restaurant-name') || '').toLowerCase();
                    const isVeg = card.getAttribute('data-is-veg') === 'true';
                    const priceVal = parseFloat(card.getAttribute('data-price') || '0');

                    // 1. Search Query Match
                    const matchesSearch = !currentSearchTerm || 
                                          name.includes(currentSearchTerm) || 
                                          desc.includes(currentSearchTerm) || 
                                          category.includes(currentSearchTerm) ||
                                          restName.includes(currentSearchTerm);

                    // 2. Category Match
                    const matchesCategory = (currentCategory === 'ALL') || 
                                            category === currentCategory.toLowerCase() ||
                                            name.includes(currentCategory.toLowerCase());

                    // 3. Dietary Match
                    const matchesDiet = !vegOnly || isVeg;

                    // 4. Working Pricing Filter
                    let matchesPrice = true;
                    if (currentPriceRange === 'UNDER_300') {
                        matchesPrice = priceVal < 300.0;
                    } else if (currentPriceRange === '300_TO_600') {
                        matchesPrice = priceVal >= 300.0 && priceVal <= 600.0;
                    } else if (currentPriceRange === 'ABOVE_600') {
                        matchesPrice = priceVal > 600.0;
                    }

                    // 5. Working Location Filter
                    let matchesLoc = true;
                    if (currentLocation !== 'ALL') {
                        matchesLoc = restLoc.includes(currentLocation.toLowerCase());
                    }

                    if (matchesSearch && matchesCategory && matchesDiet && matchesPrice && matchesLoc) {
                        card.style.display = 'flex';
                        visibleCount++;
                    } else {
                        card.style.display = 'none';
                    }
                });

                // Filter restaurants as well based on search and location
                restCards.forEach(rc => {
                    const rName = (rc.getAttribute('data-restaurant-name') || '').toLowerCase();
                    const rLoc = (rc.getAttribute('data-restaurant-location') || '').toLowerCase();
                    const matchesRSearch = !currentSearchTerm || rName.includes(currentSearchTerm);
                    const matchesRLoc = (currentLocation === 'ALL') || rLoc.includes(currentLocation.toLowerCase());
                    rc.style.display = (matchesRSearch && matchesRLoc) ? 'flex' : 'none';
                });

                // Update count badge
                if (resultsCountBadge) {
                    resultsCountBadge.innerText = 'Showing ' + visibleCount + ' ' + (visibleCount === 1 ? 'dish' : 'dishes');
                }

                // Show Empty State if 0
                if (noSearchResults) {
                    if (visibleCount === 0 && dishCards.length > 0) {
                        noSearchResults.style.display = 'block';
                        if (noResultsText) {
                            if (currentSearchTerm) {
                                noResultsText.innerText = 'No dishes found matching "' + currentSearchTerm + '". Try another keyword or reset filters.';
                            } else {
                                noResultsText.innerText = 'No dishes match the selected category, location, and price filters.';
                            }
                        }
                    } else {
                        noSearchResults.style.display = 'none';
                    }
                }

                sortDishes();
            }

            // Sorting Function
            function sortDishes() {
                if (!dishCards.length) return;

                if (currentSort === 'default') {
                    originalDishOrder.forEach(card => dishesGrid.appendChild(card));
                    if (noSearchResults) dishesGrid.appendChild(noSearchResults);
                    return;
                }

                dishCards.sort((a, b) => {
                    const priceA = parseFloat(a.getAttribute('data-price') || '0');
                    const priceB = parseFloat(b.getAttribute('data-price') || '0');
                    const ratingA = parseFloat(a.getAttribute('data-rating') || '0');
                    const ratingB = parseFloat(b.getAttribute('data-rating') || '0');
                    const nameA = a.getAttribute('data-dish-name') || '';
                    const nameB = b.getAttribute('data-dish-name') || '';

                    if (currentSort === 'price-asc') return priceA - priceB;
                    if (currentSort === 'price-desc') return priceB - priceA;
                    if (currentSort === 'rating-desc') return ratingB - ratingA;
                    if (currentSort === 'name-asc') return nameA.localeCompare(nameB);
                    return 0;
                });

                dishCards.forEach(card => dishesGrid.appendChild(card));
                if (noSearchResults) dishesGrid.appendChild(noSearchResults);
            }

            // Expose reset to global scope for button
            window.resetAllFilters = function() {
                onSearchUpdate('');
                currentCategory = 'ALL';
                categoryChips.forEach(b => {
                    b.classList.toggle('active', b.getAttribute('data-category') === 'ALL');
                });
                vegOnly = false;
                if (vegFilterToggle) vegFilterToggle.classList.remove('active-veg');
                if (sortSelect) sortSelect.value = 'default';
                currentSort = 'default';
                currentPriceRange = 'ALL';
                if (priceRangeSelect) priceRangeSelect.value = 'ALL';
                if (activePriceBadge) activePriceBadge.style.display = 'none';
                currentLocation = 'ALL';
                if (selectedLocLabel) selectedLocLabel.innerText = 'Bangalore';
                if (activeLocationBadge) activeLocationBadge.style.display = 'none';
                if (locationDropdownMenu) {
                    locationDropdownMenu.querySelectorAll('.fc-loc-item').forEach(li => {
                        li.classList.toggle('active', li.getAttribute('data-location') === 'ALL');
                    });
                }
                applyFilters();
            };

            const initialSearch = new URLSearchParams(window.location.search).get('search');
            if (initialSearch) onSearchUpdate(initialSearch);

            // Initial trigger
            applyFilters();
        })();
    </script>
</body>
</html>
