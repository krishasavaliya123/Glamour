-- phpMyAdmin SQL Dump
-- version 4.9.0.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Jul 27, 2026 at 05:58 AM
-- Server version: 10.4.6-MariaDB
-- PHP Version: 7.1.32

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET AUTOCOMMIT = 0;
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `glamour`
--

-- --------------------------------------------------------

--
-- Table structure for table `cart_items`
--

CREATE TABLE `cart_items` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantity` int(11) DEFAULT NULL,
  `size` varchar(10) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

CREATE TABLE `categories` (
  `id` int(11) NOT NULL,
  `name` varchar(80) NOT NULL,
  `slug` varchar(80) NOT NULL,
  `description` text DEFAULT NULL,
  `image_url` varchar(500) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Dumping data for table `categories`
--

INSERT INTO `categories` (`id`, `name`, `slug`, `description`, `image_url`) VALUES
(1, 'Dresses', 'dresses', 'Elegant dresses for every occasion', 'uploads/black.jpg'),
(2, 'Tops & Blouses', 'tops-&-blouses', 'Stylish tops and blouses', 'uploads/blouse2.jpg'),
(3, 'Bottoms', 'bottoms', 'Trendy skirts, pants & jeans', 'uploads/bottom.jpg'),
(4, 'Ethnic Wear', 'ethnic-wear', 'Traditional & contemporary ethnic fashion', 'uploads/embarodi.jpg'),
(5, 'Western Wear', 'western-wear', 'Modern western fashion essentials', 'uploads/skirt.jpg'),
(6, 'Accessories', 'accessories', 'Complete your look with our accessories', 'uploads/necklace.png');

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE `orders` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `total` decimal(10,2) NOT NULL,
  `status` varchar(30) DEFAULT NULL,
  `address` text NOT NULL,
  `city` varchar(100) DEFAULT NULL,
  `state` varchar(100) DEFAULT NULL,
  `pincode` varchar(10) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `payment_method` varchar(30) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Dumping data for table `orders`
--

INSERT INTO `orders` (`id`, `user_id`, `total`, `status`, `address`, `city`, `state`, `pincode`, `phone`, `payment_method`, `created_at`) VALUES
(1, 2, '3499.00', 'Delivered', 'krisha', 'Mumbai', 'Maharashtra', '400001', '5245125632', 'COD', '2026-07-27 03:54:03'),
(2, 3, '9498.00', 'Shipped', 'aaa', 'Mumbai', 'Maharashtra', '400001', '4125632145', 'UPI', '2026-07-27 03:55:31'),
(3, 2, '2299.00', 'Confirmed', 'krisha', 'Mumbai', 'Maharashtra', '400001', '5245125632', 'Card', '2026-07-27 03:57:18');

-- --------------------------------------------------------

--
-- Table structure for table `order_items`
--

CREATE TABLE `order_items` (
  `id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantity` int(11) DEFAULT NULL,
  `price` decimal(10,2) NOT NULL,
  `size` varchar(10) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Dumping data for table `order_items`
--

INSERT INTO `order_items` (`id`, `order_id`, `product_id`, `quantity`, `price`, `size`) VALUES
(1, 1, 1, 1, '3499.00', 'M'),
(2, 2, 11, 1, '7999.00', 'M'),
(3, 2, 5, 1, '1499.00', 'M'),
(4, 3, 12, 1, '2299.00', 'M');

-- --------------------------------------------------------

--
-- Table structure for table `products`
--

CREATE TABLE `products` (
  `id` int(11) NOT NULL,
  `name` varchar(200) NOT NULL,
  `slug` varchar(200) NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `sale_price` decimal(10,2) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `image_url` varchar(500) DEFAULT NULL,
  `category_id` int(11) NOT NULL,
  `stock` int(11) DEFAULT NULL,
  `featured` tinyint(1) DEFAULT NULL,
  `sizes` varchar(100) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Dumping data for table `products`
--

INSERT INTO `products` (`id`, `name`, `slug`, `price`, `sale_price`, `description`, `image_url`, `category_id`, `stock`, `featured`, `sizes`, `created_at`) VALUES
(1, 'Classic Black Dress', 'classic-black-dress', '3499.00', NULL, 'The quintessential little black dress. Timeless elegance for any occasion', 'uploads/black.jpg', 1, 19, 1, 'S,M,L,XL', '2026-07-27 03:19:00'),
(2, 'Floral Midi Dress', 'floral-midi-dress', '2499.00', '1999.00', 'Light and breezy floral midi dress ideal for brunches and daytime events.', 'uploads/floral.jpg', 1, 25, 1, 'S,M,L,XL', '2026-07-27 03:21:10'),
(3, 'Velvet Evening Gown', 'velvet-evening-gown', '4999.00', '3999.00', 'A stunning velvet evening gown with a flattering silhouette. Perfect for formal events and galas.', 'uploads/velvet_dress.jpg', 1, 15, 1, 'S,M,L,XL', '2026-07-27 03:24:15'),
(4, 'Silk Blouse Ivory', 'silk-blouse-ivory', '1999.00', '1599.00', 'Luxurious silk blouse in ivory. Pairs beautifully with both casual and formal bottoms.', 'uploads/blouse.jpg', 2, 30, 1, 'S,M,L,XL', '2026-07-27 03:26:47'),
(5, 'High-Waist Palazzo Pants', 'high-waist-palazzo-pants', '1899.00', '1499.00', 'Comfortable and elegant high-waist palazzo pants. Flowy fabric for all-day comfort.', 'uploads/plazo.jpg', 3, 21, 1, 'S,M,L,XL', '2026-07-27 03:28:08'),
(6, 'Embroidered Anarkali Suit', 'embroidered-anarkali-suit', '5999.00', '4999.00', 'Gorgeous embroidered Anarkali suit with intricate handwork. Perfect for festivals and weddings.', 'uploads/embarodi.jpg', 4, 10, 1, 'S,M,L,XL', '2026-07-27 03:30:23'),
(7, 'Leather Biker Jacket', 'leather-biker-jacket', '6999.00', '5499.00', 'Premium faux leather biker jacket. Edgy and stylish for a bold statement.', 'uploads/jacket.jpg', 5, 12, 0, 'S,M,L,XL', '2026-07-27 03:32:14'),
(8, 'Pearl Necklace Set', 'pearl-necklace-set', '999.00', '799.00', 'Elegant pearl necklace and earring set. Adds a touch of sophistication.', 'uploads/necklace.png', 6, 50, 0, 'S,M,L,XL', '2026-07-27 03:33:02'),
(9, 'Designer Clutch Bag', 'designer-clutch-bag', '1499.00', NULL, 'Chic designer clutch bag with gold-tone hardware. Perfect for evening outings.', 'uploads/bag.jpg', 6, 25, 0, 'S,M,L,XL', '2026-07-27 03:34:55'),
(10, 'Denim Jumpsuit', 'denim-jumpsuit', '3299.00', NULL, 'Trendy denim jumpsuit with a modern cut. One-piece styling made easy.', 'uploads/jumpsuit.jpg', 5, 15, 1, 'S,M,L,XL', '2026-07-27 03:37:14'),
(11, 'Banarasi Silk Saree', 'banarasi-silk-saree', '7999.00', NULL, 'Authentic Banarasi silk saree with golden zari work. A timeless masterpiece.', 'uploads/saree.jpg', 4, 7, 1, 'S,M,L,XL', '2026-07-27 03:38:16'),
(12, 'Black Jeans', 'black-jeans', '2299.00', NULL, 'Classic black jeans with stretch comfort. A wardrobe essential.', 'uploads/bottom.jpg', 3, 39, 1, 'S,M,L,XL', '2026-07-27 03:40:08'),
(13, 'Cotton Blouse', 'cotton-blouse', '1299.00', NULL, 'Women cotton stretchable blouse', 'uploads/blouse2.jpg', 2, 35, 0, 'S,M,L,XL', '2026-07-27 03:43:00'),
(14, 'Linen Button Shirt', 'linen-button-shirt', '1799.00', NULL, 'Premium linen button-down shirt. Effortlessly chic for work or casual wear.', 'uploads/shirt.jpg', 2, 20, 0, 'S,M,L,XL', '2026-07-27 03:45:36'),
(15, 'Pleated Midi Skirt', 'pleated-midi-skirt', '1699.00', NULL, 'Elegant pleated midi skirt with a beautiful drape. Perfect for office and events.', 'uploads/maxiskirt.jpg', 3, 18, 0, 'S,M,L,XL', '2026-07-27 03:47:44'),
(16, 'Cotton Kurti Set', 'cotton-kurti-set', '1499.00', NULL, 'Comfortable cotton kurti set with matching dupatta. Perfect for daily ethnic wear.', 'uploads/kurti.jpg', 4, 30, 0, 'S,M,L,XL', '2026-07-27 03:48:28'),
(17, 'Boho Maxi Skirt', 'boho-maxi-skirt', '1999.00', '1599.00', 'Flowy bohemian maxi skirt with a beautiful print. Festival-ready fashion.', 'uploads/skirt.jpg', 5, 20, 0, 'S,M,L,XL', '2026-07-27 03:49:28'),
(18, 'Silk Scarf Collection', 'silk-scarf-collection', '699.00', '549.00', 'Versatile silk scarves in beautiful prints. Style them multiple ways.', 'uploads/scarf.jpg', 6, 40, 1, 'S,M,L,XL', '2026-07-27 03:50:28');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(120) NOT NULL,
  `password_hash` varchar(256) NOT NULL,
  `is_admin` tinyint(1) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `password_hash`, `is_admin`, `phone`, `created_at`) VALUES
(1, 'admin', 'admin@gmail.com', 'scrypt:32768:8:1$8v9yuBFeiTI6JmdK$439a85b7bb42499c3f07852489996d02eae0a61bc16c17f6b12eff5edb5aa49b803fbfc2b3d11a5223e5dcbc3f60e6a11e4b1edd660d616a9c75ac9ebbfacd9c', 1, '', '2026-07-22 03:32:31'),
(2, 'krisha', 'krisha@gmail.com', 'scrypt:32768:8:1$0XPKmVNpXKBkoKXG$1bbccbe490a1d8e2431d23a836e7559f28e4d211c89b2c1b166f584eaf677a0ff63d680e330039c354520e1ff9a4c8d675d8c9d0efc1f9cd2a4402c79a8c8ef9', 0, '', '2026-07-22 03:32:57'),
(3, 'aaa', 'aaa@gmail.com', 'scrypt:32768:8:1$g5G5IdCtKxLmqzVC$ab89281961ce4a5453ddc0cce9b7933da9289920be914884231fdb57f90ce6f38257b1c3e1e5be11049765640a9db4023bd7e1004cfcbcb2af80282ea58b299d', 0, '', '2026-07-22 03:33:16'),
(4, 'diya', 'diya123@gmail.com', 'scrypt:32768:8:1$b7CbHv2fsQHFIxAI$67aeac42f0d310564f36e0a6341c39da2237050b0752f23ef546a3a46e3865c6822238b22584042b73743c1bb20831abcaec1f322575638bfece810cf9d197ca', 0, '', '2026-07-22 03:33:40'),
(5, 'komal', 'komal123@gmail.com', 'scrypt:32768:8:1$XmXIEID6aejVzrWK$cf9f4110c2223ebbc24732a39c92d02114a624b45b6afdc0af0a7ddb3ceb61077e946c8c2f8d0618ff17f9563a65878dc5f83e484bc87838694238b291bc7a98', 0, '', '2026-07-22 03:34:02');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `cart_items`
--
ALTER TABLE `cart_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `product_id` (`product_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `order_items`
--
ALTER TABLE `order_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `product_id` (`product_id`),
  ADD KEY `order_id` (`order_id`);

--
-- Indexes for table `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`id`),
  ADD KEY `category_id` (`category_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `cart_items`
--
ALTER TABLE `cart_items`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `order_items`
--
ALTER TABLE `order_items`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `products`
--
ALTER TABLE `products`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `cart_items`
--
ALTER TABLE `cart_items`
  ADD CONSTRAINT `cart_items_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`),
  ADD CONSTRAINT `cart_items_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `order_items`
--
ALTER TABLE `order_items`
  ADD CONSTRAINT `order_items_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`),
  ADD CONSTRAINT `order_items_ibfk_2` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`);

--
-- Constraints for table `products`
--
ALTER TABLE `products`
  ADD CONSTRAINT `products_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
