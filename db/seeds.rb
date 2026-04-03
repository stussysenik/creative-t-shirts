# frozen_string_literal: true

puts "Seeding database..."

# Admin user
admin = User.find_or_create_by!(email_address: "admin@creativetees.com") do |u|
  u.name = "Admin"
  u.password = "password123"
  u.password_confirmation = "password123"
  u.role = :admin
end
puts "  Admin: admin@creativetees.com / password123"

# Collections
collections = [
  { title: "Motivational", description: "Words that push you forward", position: 1 },
  { title: "Tech Humor", description: "If you know, you know", position: 2 },
  { title: "Minimalist", description: "Less is more", position: 3 },
  { title: "Sarcastic", description: "For those who speak fluent sarcasm", position: 4 }
]

collections.each do |attrs|
  Collection.find_or_create_by!(title: attrs[:title]) do |c|
    c.assign_attributes(attrs)
  end
end
puts "  Created #{Collection.count} collections"

# Products with creative titles
products = [
  # Motivational
  { title: "Ship It", tagline: "SHIP IT", description: "For the builders who ship. Stop polishing, start shipping.", base_price_cents: 2999, collection: "Motivational", featured: true },
  { title: "Do The Hard Thing", tagline: "DO THE HARD THING", description: "The easy path is crowded.", base_price_cents: 2999, collection: "Motivational" },
  { title: "Built Different", tagline: "BUILT DIFFERENT", description: "Not better. Not worse. Different.", base_price_cents: 2999, collection: "Motivational", featured: true },
  { title: "Keep Going", tagline: "KEEP GOING", description: "Two words. Infinite power.", base_price_cents: 2499, collection: "Motivational" },

  # Tech Humor
  { title: "It Works On My Machine", tagline: "IT WORKS ON MY MACHINE", description: "The developer's universal defense.", base_price_cents: 2999, collection: "Tech Humor", featured: true },
  { title: "404 Sleep Not Found", tagline: "404 SLEEP NOT FOUND", description: "For the nocturnal coders.", base_price_cents: 2999, collection: "Tech Humor" },
  { title: "sudo make me a sandwich", tagline: "sudo make me a sandwich", description: "With great power comes great sandwiches.", base_price_cents: 2999, collection: "Tech Humor", featured: true },
  { title: "I Told My Wife She Was Drawing Her Eyebrows Too High", tagline: "SHE LOOKED SURPRISED", description: "Classic dad joke energy.", base_price_cents: 2499, collection: "Tech Humor" },

  # Minimalist
  { title: ".", tagline: ".", description: "A single period. A complete thought.", base_price_cents: 3499, collection: "Minimalist", featured: true },
  { title: "enough", tagline: "enough", description: "You are enough. This is enough.", base_price_cents: 2999, collection: "Minimalist" },
  { title: "breathe", tagline: "breathe", description: "A gentle reminder.", base_price_cents: 2999, collection: "Minimalist" },

  # Sarcastic
  { title: "I'm Not Arguing", tagline: "I'M NOT ARGUING, I'M EXPLAINING WHY I'M RIGHT", description: "There's a difference.", base_price_cents: 2999, collection: "Sarcastic", featured: true },
  { title: "Monday Should Be Optional", tagline: "MONDAY SHOULD BE OPTIONAL", description: "Petition starts here.", base_price_cents: 2499, collection: "Sarcastic" },
  { title: "I'm Silently Correcting Your Grammar", tagline: "I'M SILENTLY CORRECTING YOUR GRAMMAR", description: "You're welcome.", base_price_cents: 2999, collection: "Sarcastic", featured: true }
]

sizes = %w[xs s m l xl xxl]
colors = [
  { name: "Black", hex: "#1a1a1a" },
  { name: "White", hex: "#ffffff" },
  { name: "Navy", hex: "#1a1a2e" },
  { name: "Heather Gray", hex: "#9ca3af" }
]

products.each do |attrs|
  collection_title = attrs.delete(:collection)
  product = Product.find_or_create_by!(title: attrs[:title]) do |p|
    p.assign_attributes(attrs.merge(status: :active))
  end

  # Add to collection
  collection = Collection.find_by!(title: collection_title)
  CollectionProduct.find_or_create_by!(product: product, collection: collection)

  # Create variants
  sizes.each do |size|
    colors.each do |color|
      product.variants.find_or_create_by!(size: size, color: color[:name]) do |v|
        v.color_hex = color[:hex]
        v.price_cents = attrs[:base_price_cents]
        v.sku = "#{product.title.parameterize}-#{size}-#{color[:name].parameterize}"
        v.in_stock = true
      end
    end
  end
end

puts "  Created #{Product.count} products with #{Variant.count} variants"

# Discount code
DiscountCode.find_or_create_by!(code: "WELCOME10") do |d|
  d.discount_type = :percentage
  d.discount_value = 10
  d.active = true
end
puts "  Created discount code: WELCOME10 (10% off)"

puts "Done!"
