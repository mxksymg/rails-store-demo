# Routing configuration file. Maps URLs to controllers and actions
# Defines which HTTP requests (GET, POST, PATCH, DELETE) and paths are routed to specific controller actions
Rails.application.routes.draw do
  # The routes below were generated automatically by `rails generate controller ...`
  # They are unnecessary because reviews and images are handled by nested resources defined below. They are unused but do not cause any errors
  get "reviews/create"
  get "reviews/update"
  get "reviews/destroy"
  get "product_images/create"
  get "product_images/destroy"
  get "profiles/edit"
  get "profiles/update"
    # User profile, orders, and cart routes were also generated automatically but are redundant because dedicated resource and resources routes
    # are defined below
    get "orders/new"
    get "orders/create"
    get "orders/show"
    get "carts/show"
  # Devise provides all routes for user authentication, including sign in, registration, password reset, email confirmation, and related actions
  # devise_for :users generates all routes for the User model
  # controllers: { registrations: "users/registrations" } overrides the default Devise registrations controller
  # allowing custom logic (e.g. auto-login after registration)
  devise_for :users, controllers: { registrations: "users/registrations" }
  # namespace :admin prefixes all routes with /admin and routes them to controllers in app/controllers/admin/
  # For example /admin/orders maps to Admin::OrdersController#index
  # index - list of orders. Admin needs an overview of all orders to understand store activity. Includes filtering, sorting, and status overview
  # show - order details. Admin can see ordered products, customer data, delivery address, and total value - required for order processing
  # update - change order status. Admin updates order status (e.g. new, paid, shipped, delivered) Core functionality for managing order workflow
  # new and create - not needed. Orders are created by customers in the storefront (OrdersController#create)
  # Admin should not manually create orders, this is handled by the system
  # edit - also not needed. Admin does not edit full orders (products, address, price) Orders are treated as immutable documents
  # Changes are handled by system or via status updates (update action)

  namespace :admin do
    resources :orders, only: [ :index, :update, :show ]
    # resources :users, only: [:index] is an intentional restriction. It allows admin to view the list of users only, but does not allow any modifications (create, update, destroy)
    resources :users, only: [ :index ]
  end
  # resource :profile (singular) because each user has only one profile. Creates routes without :id parameter, using current_user instead
  resource :profile, only: [ :edit, :update ]
  # resources :products generates all standard REST routes for products
  resources :products do
    # resource :favorite - product like (only create and destroy)
    resource :favorite, only: [ :create, :destroy ]
    # resources :images - product images (create and destroy) "product_images" says do not use the default ImagesController.
    # Instead use ProductImagesController for handling product images. To check the route use rails routes | grep images
    resources :images, only: [ :create, :destroy ], controller: "product_images"
    # resources :reviews - ability to add reviews (via form on product page), to edit own review (if user has permission),to delete review (by author or admin)
    resources :reviews, only: [ :create, :update, :destroy ]
  end
  # resource :cart (singular) because each user has only one cart, generates show and destroy routes
  resource :cart, only: [ :show, :destroy ] do
    # add - adds a product to the cart (POST /cart/add/:product_id)
    # post - HTTP method, "add/:product_id" - URL pattern (e.g. /cart/add/5)
    # to: "carts#add" - maps to controller and action. When a POST request is sent to this path, it is routed to CartsController and the add action is executed
    # as: :add - rails takes the name from `as:`, adds _path and includes the parent prefix (cart) As a result, the route helper becomes : add_cart_path
    post "add/:product_id", to: "carts#add", as: :add
    # remove - removes a product from the cart (DELETE /cart/remove/:product_id)
    delete "remove/:product_id", to: "carts#remove", as: :remove
  end

  resources :orders, only: [ :index, :create, :show ]
  # HTTP method - GET . Renders page, does not modify data.
  # URL path: /checkout. Controller and action: OrdersController#new. Named helper : checkout_path, generated automatically by Rails
  # After clicking "Proceed to checkout", the user is redirected to /checkout where they see order summary, delivery address, and can confirm the order
  # This is the final step before placing an order
  get "checkout", to: "orders#new"
  # HTTP method: GET. Used only in this demo. In a real app it should be POST/PATCH)
  # URL path: /demo_payment/5 (where 5 is the order ID). Controller and action: OrdersController#demo_payment. :order_id contains the order ID
  # Named helper : demo_payment_path(@order)
  # After creating an order, the user is redirected here to simulate a payment process (e.g. BLIK payment)
  get "demo_payment/:order_id", to: "orders#demo_payment", as: :demo_payment
  # Logged-in user can access /dashboard to see a list of products they have liked
  # This is their personal space where they can view their favorite products
  # The navbar contains a "My Favorites" link that redirects to this page
  get "dashboard", to: "dashboard#index"
  # HTTP method - GET. URL path: /up.  Controller and action: Rails::HealthController#show (built-in Rails controller)
  # Helper: rails_health_check_path
  # Used by monitoring tools (e.g. load balancers, Kubernetes, Uptime Robot) to check if the application is running and responding
  # Returns : 200 OK if the application is healthy. This is a standard route in new Rails applications
  get "up" => "rails/health#show", as: :rails_health_check
  # When a user enters the root URL of the application (e.g. myshop.com), they are redirected to the products list page
  # This is the main route of the application because it is the first page the user sees
  root "products#index"
end
