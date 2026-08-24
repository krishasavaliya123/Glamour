import os
from flask import Flask, render_template, request, redirect, url_for, session, flash, jsonify
from werkzeug.security import generate_password_hash, check_password_hash
from werkzeug.utils import secure_filename
from functools import wraps
from models import db, User, Category, Product, CartItem, Order, OrderItem

# ─── App Setup ───────────────────────────────────────────────────────────────
app = Flask(__name__)
app.config['SECRET_KEY'] = 'glamour-secret-key-2026'
import pymysql
pymysql.install_as_MySQLdb()

app.config['SQLALCHEMY_DATABASE_URI'] = 'mysql+pymysql://root:@localhost/glamour'
app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False

UPLOAD_FOLDER = os.path.join('static', 'uploads')
os.makedirs(UPLOAD_FOLDER, exist_ok=True)
app.config['UPLOAD_FOLDER'] = UPLOAD_FOLDER
ALLOWED_EXTENSIONS = {'png', 'jpg', 'jpeg', 'gif','jfif'}

def allowed_file(filename):
    return '.' in filename and \
           filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS

db.init_app(app)


# ─── Helpers / Decorators ────────────────────────────────────────────────────
def login_required(f):
    @wraps(f)
    def decorated(*args, **kwargs):
        if 'user_id' not in session:
            flash('Please login to continue.', 'warning')
            return redirect(url_for('login'))
        return f(*args, **kwargs)
    return decorated


def admin_required(f):
    @wraps(f)
    def decorated(*args, **kwargs):
        if 'user_id' not in session:
            flash('Please login to continue.', 'warning')
            return redirect(url_for('login'))
        user = User.query.get(session['user_id'])
        if not user or not user.is_admin:
            flash('Admin access required.', 'danger')
            return redirect(url_for('index'))
        return f(*args, **kwargs)
    return decorated


@app.context_processor
def inject_globals():
    """Inject global variables into all templates."""
    cart_count = 0
    current_user = None
    if 'user_id' in session:
        current_user = User.query.get(session['user_id'])
        cart_count = CartItem.query.filter_by(user_id=session['user_id']).count()
    categories = Category.query.all()
    return dict(
        current_user=current_user,
        cart_count=cart_count,
        all_categories=categories
    )

@app.template_filter('img_url')
def img_url_filter(url):
    if not url: return ''
    if url.startswith('http'): return url
    return url_for('static', filename=url)


# ═══════════════════════════════════════════════════════════════════════════════
# PUBLIC ROUTES
# ═══════════════════════════════════════════════════════════════════════════════

@app.route('/')
def index():
    featured = Product.query.filter_by(featured=True).limit(8).all()
    new_arrivals = Product.query.order_by(Product.created_at.desc()).limit(8).all()
    categories = Category.query.all()
    return render_template('index.html',
                           featured=featured,
                           new_arrivals=new_arrivals,
                           categories=categories)


@app.route('/products')
def products():
    page = request.args.get('page', 1, type=int)
    category_slug = request.args.get('category', '')
    sort = request.args.get('sort', 'newest')
    search = request.args.get('search', '')

    query = Product.query

    if category_slug:
        cat = Category.query.filter_by(slug=category_slug).first()
        if cat:
            query = query.filter_by(category_id=cat.id)

    if search:
        query = query.filter(Product.name.ilike(f'%{search}%'))

    if sort == 'price_low':
        query = query.order_by(Product.price.asc())
    elif sort == 'price_high':
        query = query.order_by(Product.price.desc())
    else:
        query = query.order_by(Product.created_at.desc())

    pagination = query.paginate(page=page, per_page=12, error_out=False)
    categories = Category.query.all()

    return render_template('products.html',
                           products=pagination.items,
                           pagination=pagination,
                           categories=categories,
                           current_category=category_slug,
                           current_sort=sort,
                           search=search)


@app.route('/product/<slug>')
def product_detail(slug):
    product = Product.query.filter_by(slug=slug).first_or_404()
    related = Product.query.filter(
        Product.category_id == product.category_id,
        Product.id != product.id
    ).limit(4).all()
    return render_template('product_detail.html', product=product, related=related)


@app.route('/api/search')
def api_search():
    q = request.args.get('q', '').strip()
    if len(q) < 2:
        return jsonify([])

    products = Product.query.filter(Product.name.ilike(f'%{q}%')).limit(5).all()
    results = [
        {
            'id': p.id,
            'name': p.name,
            'slug': p.slug,
            'price': p.display_price,
            'image_url': url_for('static', filename=p.image_url) if p.image_url and not p.image_url.startswith('http') else p.image_url
        } for p in products
    ]
    return jsonify(results)


# ─── Auth ────────────────────────────────────────────────────────────────────
@app.route('/register', methods=['GET', 'POST'])
def register():
    if request.method == 'POST':
        name = request.form.get('name', '').strip()
        email = request.form.get('email', '').strip().lower()
        password = request.form.get('password', '')
        confirm = request.form.get('confirm_password', '')

        if not name or not email or not password:
            flash('All fields are required.', 'danger')
            return redirect(url_for('register'))
        if password != confirm:
            flash('Passwords do not match.', 'danger')
            return redirect(url_for('register'))
        if User.query.filter_by(email=email).first():
            flash('Email already registered.', 'danger')
            return redirect(url_for('register'))

        user = User(
            name=name,
            email=email,
            password_hash=generate_password_hash(password)
        )
        db.session.add(user)
        db.session.commit()

        session['user_id'] = user.id
        flash('Account created successfully! Welcome!', 'success')
        return redirect(url_for('index'))

    return render_template('register.html')


@app.route('/login', methods=['GET', 'POST'])
def login():
    if request.method == 'POST':
        email = request.form.get('email', '').strip().lower()
        password = request.form.get('password', '')

        user = User.query.filter_by(email=email).first()
        if user and check_password_hash(user.password_hash, password):
            session['user_id'] = user.id
            flash(f'Welcome back, {user.name}!', 'success')
            if user.is_admin:
                return redirect(url_for('admin_dashboard'))
            return redirect(url_for('index'))
        else:
            flash('Invalid email or password.', 'danger')

    return render_template('login.html')


@app.route('/logout')
def logout():
    session.clear()
    flash('Logged out successfully.', 'info')
    return redirect(url_for('index'))


# ─── Cart ────────────────────────────────────────────────────────────────────
@app.route('/cart')
@login_required
def cart():
    items = CartItem.query.filter_by(user_id=session['user_id']).all()
    total = sum(item.product.display_price * item.quantity for item in items)
    return render_template('cart.html', items=items, total=total)


@app.route('/cart/add', methods=['POST'])
@login_required
def cart_add():
    product_id = request.form.get('product_id', type=int)
    quantity = request.form.get('quantity', 1, type=int)
    size = request.form.get('size', 'M')

    product = Product.query.get_or_404(product_id)

    existing = CartItem.query.filter_by(
        user_id=session['user_id'],
        product_id=product_id,
        size=size
    ).first()

    if existing:
        existing.quantity += quantity
    else:
        item = CartItem(
            user_id=session['user_id'],
            product_id=product_id,
            quantity=quantity,
            size=size
        )
        db.session.add(item)

    db.session.commit()
    flash(f'"{product.name}" added to cart!', 'success')

    if request.headers.get('X-Requested-With') == 'XMLHttpRequest':
        count = CartItem.query.filter_by(user_id=session['user_id']).count()
        return jsonify({'success': True, 'cart_count': count})

    return redirect(request.referrer or url_for('products'))


@app.route('/cart/update', methods=['POST'])
@login_required
def cart_update():
    item_id = request.form.get('item_id', type=int)
    quantity = request.form.get('quantity', 1, type=int)

    item = CartItem.query.get_or_404(item_id)
    if item.user_id != session['user_id']:
        flash('Unauthorized.', 'danger')
        return redirect(url_for('cart'))

    if quantity <= 0:
        db.session.delete(item)
    else:
        item.quantity = quantity

    db.session.commit()
    return redirect(url_for('cart'))


@app.route('/cart/remove/<int:item_id>', methods=['POST'])
@login_required
def cart_remove(item_id):
    item = CartItem.query.get_or_404(item_id)
    if item.user_id == session['user_id']:
        db.session.delete(item)
        db.session.commit()
        flash('Item removed from cart.', 'info')
    return redirect(url_for('cart'))


# ─── Checkout & Orders ──────────────────────────────────────────────────────
@app.route('/checkout', methods=['GET', 'POST'])
@login_required
def checkout():
    items = CartItem.query.filter_by(user_id=session['user_id']).all()
    if not items:
        flash('Your cart is empty.', 'warning')
        return redirect(url_for('products'))

    total = sum(item.product.display_price * item.quantity for item in items)

    if request.method == 'POST':
        address = request.form.get('address', '').strip()
        city = request.form.get('city', '').strip()
        state = request.form.get('state', '').strip()
        pincode = request.form.get('pincode', '').strip()
        phone = request.form.get('phone', '').strip()
        payment = request.form.get('payment_method', 'COD')

        if not address or not city or not phone:
            flash('Please fill in all required fields.', 'danger')
            return render_template('checkout.html', items=items, total=total)

        order = Order(
            user_id=session['user_id'],
            total=total,
            address=address,
            city=city,
            state=state,
            pincode=pincode,
            phone=phone,
            payment_method=payment,
            status='Confirmed'
        )
        db.session.add(order)
        db.session.flush()

        for cart_item in items:
            oi = OrderItem(
                order_id=order.id,
                product_id=cart_item.product_id,
                quantity=cart_item.quantity,
                price=cart_item.product.display_price,
                size=cart_item.size
            )
            db.session.add(oi)
            # Decrease stock
            cart_item.product.stock = max(0, cart_item.product.stock - cart_item.quantity)

        # Clear cart
        CartItem.query.filter_by(user_id=session['user_id']).delete()
        db.session.commit()

        flash('Order placed successfully!', 'success')
        return redirect(url_for('order_confirmation', order_id=order.id))

    return render_template('checkout.html', items=items, total=total)


@app.route('/order/<int:order_id>')
@login_required
def order_confirmation(order_id):
    order = Order.query.get_or_404(order_id)
    if order.user_id != session['user_id'] and not (session.get('user_id') and User.query.get(session['user_id']).is_admin):
        flash('Unauthorized.', 'danger')
        return redirect(url_for('index'))
    return render_template('order_confirmation.html', order=order)


# ─── Profile ────────────────────────────────────────────────────────────────
@app.route('/profile')
@login_required
def profile():
    user = User.query.get(session['user_id'])
    orders = Order.query.filter_by(user_id=user.id).order_by(Order.created_at.desc()).all()
    return render_template('profile.html', user=user, orders=orders)


# ═══════════════════════════════════════════════════════════════════════════════
# ADMIN ROUTES
# ═══════════════════════════════════════════════════════════════════════════════

@app.route('/admin')
@admin_required
def admin_dashboard():
    total_orders = Order.query.count()
    total_revenue = db.session.query(db.func.sum(Order.total)).scalar() or 0
    total_products = Product.query.count()
    total_users = User.query.count()
    recent_orders = Order.query.order_by(Order.created_at.desc()).limit(10).all()
    return render_template('admin/dashboard.html',
                           total_orders=total_orders,
                           total_revenue=total_revenue,
                           total_products=total_products,
                           total_users=total_users,
                           recent_orders=recent_orders)


# ─── Admin Products ─────────────────────────────────────────────────────────
@app.route('/admin/products')
@admin_required
def admin_products():
    products = Product.query.order_by(Product.created_at.desc()).all()
    return render_template('admin/products.html', products=products)


@app.route('/admin/products/add', methods=['GET', 'POST'])
@admin_required
def admin_product_add():
    categories = Category.query.all()
    if request.method == 'POST':
        name = request.form.get('name', '').strip()
        slug = name.lower().replace(' ', '-').replace("'", '').replace(',', '')
        price = request.form.get('price', 0, type=float)
        sale_price = request.form.get('sale_price', type=float)
        description = request.form.get('description', '')
        
        image_url = request.form.get('image_url', '')
        if 'image_file' in request.files:
            file = request.files['image_file']
            if file and file.filename != '' and allowed_file(file.filename):
                filename = secure_filename(file.filename)
                file.save(os.path.join(app.config['UPLOAD_FOLDER'], filename))
                image_url = f"uploads/{filename}"

        category_id = request.form.get('category_id', type=int)
        stock = request.form.get('stock', 0, type=int)
        featured = 'featured' in request.form
        sizes = request.form.get('sizes', 'S,M,L,XL')

        if sale_price == 0:
            sale_price = None

        product = Product(
            name=name, slug=slug, price=price, sale_price=sale_price,
            description=description, image_url=image_url,
            category_id=category_id, stock=stock, featured=featured, sizes=sizes
        )
        db.session.add(product)
        db.session.commit()
        flash('Product added successfully!', 'success')
        return redirect(url_for('admin_products'))

    return render_template('admin/product_form.html', product=None, categories=categories)


@app.route('/admin/products/edit/<int:product_id>', methods=['GET', 'POST'])
@admin_required
def admin_product_edit(product_id):
    product = Product.query.get_or_404(product_id)
    categories = Category.query.all()

    if request.method == 'POST':
        product.name = request.form.get('name', '').strip()
        product.slug = product.name.lower().replace(' ', '-').replace("'", '').replace(',', '')
        product.price = request.form.get('price', 0, type=float)
        sale_price = request.form.get('sale_price', type=float)
        product.sale_price = sale_price if sale_price else None
        product.description = request.form.get('description', '')
        
        image_url = request.form.get('image_url', '')
        if 'image_file' in request.files:
            file = request.files['image_file']
            if file and file.filename != '' and allowed_file(file.filename):
                filename = secure_filename(file.filename)
                file.save(os.path.join(app.config['UPLOAD_FOLDER'], filename))
                image_url = f"uploads/{filename}"
                
        if image_url:
            product.image_url = image_url

        product.category_id = request.form.get('category_id', type=int)
        product.stock = request.form.get('stock', 0, type=int)
        product.featured = 'featured' in request.form
        product.sizes = request.form.get('sizes', 'S,M,L,XL')

        db.session.commit()
        flash('Product updated successfully!', 'success')
        return redirect(url_for('admin_products'))

    return render_template('admin/product_form.html', product=product, categories=categories)


@app.route('/admin/products/delete/<int:product_id>', methods=['POST'])
@admin_required
def admin_product_delete(product_id):
    product = Product.query.get_or_404(product_id)
    db.session.delete(product)
    db.session.commit()
    flash('Product deleted.', 'info')
    return redirect(url_for('admin_products'))


# ─── Admin Categories ───────────────────────────────────────────────────────
@app.route('/admin/categories', methods=['GET', 'POST'])
@admin_required
def admin_categories():
    if request.method == 'POST':
        name = request.form.get('name', '').strip()
        slug = name.lower().replace(' ', '-')
        description = request.form.get('description', '')
        
        image_url = request.form.get('image_url', '')
        if 'image_file' in request.files:
            file = request.files['image_file']
            if file and file.filename != '' and allowed_file(file.filename):
                filename = secure_filename(file.filename)
                file.save(os.path.join(app.config['UPLOAD_FOLDER'], filename))
                image_url = f"uploads/{filename}"

        if name:
            cat = Category(name=name, slug=slug, description=description, image_url=image_url)
            db.session.add(cat)
            db.session.commit()
            flash('Category added!', 'success')

        return redirect(url_for('admin_categories'))

    categories = Category.query.all()
    return render_template('admin/categories.html', categories=categories)


@app.route('/admin/categories/delete/<int:cat_id>', methods=['POST'])
@admin_required
def admin_category_delete(cat_id):
    cat = Category.query.get_or_404(cat_id)
    if cat.products:
        flash('Cannot delete category with products. Remove products first.', 'danger')
    else:
        db.session.delete(cat)
        db.session.commit()
        flash('Category deleted.', 'info')
    return redirect(url_for('admin_categories'))


# ─── Admin Orders ────────────────────────────────────────────────────────────
@app.route('/admin/orders')
@admin_required
def admin_orders():
    orders = Order.query.order_by(Order.created_at.desc()).all()
    return render_template('admin/orders.html', orders=orders)


@app.route('/admin/orders/update/<int:order_id>', methods=['POST'])
@admin_required
def admin_order_update(order_id):
    order = Order.query.get_or_404(order_id)
    new_status = request.form.get('status', order.status)
    order.status = new_status
    db.session.commit()
    flash(f'Order #{order.id} status updated to {new_status}.', 'success')
    return redirect(url_for('admin_orders'))


# ─── Admin Users ─────────────────────────────────────────────────────────────
@app.route('/admin/users')
@admin_required
def admin_users():
    users = User.query.order_by(User.created_at.desc()).all()
    return render_template('admin/users.html', users=users)


@app.route('/admin/users/toggle/<int:user_id>', methods=['POST'])
@admin_required
def admin_user_toggle(user_id):
    user = User.query.get_or_404(user_id)
    if user.id == session['user_id']:
        flash('Cannot change your own admin status.', 'danger')
    else:
        user.is_admin = not user.is_admin
        db.session.commit()
        flash(f'{"Granted" if user.is_admin else "Revoked"} admin access for {user.name}.', 'success')
    return redirect(url_for('admin_users'))


# ═══════════════════════════════════════════════════════════════════════════════
# RUN
# ═══════════════════════════════════════════════════════════════════════════════
if __name__ == '__main__':
    with app.app_context():
        db.create_all()
    app.run(debug=True, port=5000)
