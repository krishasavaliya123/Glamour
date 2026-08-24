// ═══════════════════════════════════════════════════════════════════════════
// GLAMOUR — Main JavaScript
// ═══════════════════════════════════════════════════════════════════════════

document.addEventListener('DOMContentLoaded', () => {
    initMobileMenu();
    initFlashMessages();
    initQuantityControls();
    initSortSelect();
    initSearchBar();
});

// ─── Mobile Menu ─────────────────────────────────────────────────────────────
function initMobileMenu() {
    const toggle = document.querySelector('.mobile-toggle');
    const links = document.querySelector('.navbar-links');
    if (toggle && links) {
        toggle.addEventListener('click', () => {
            links.classList.toggle('active');
        });
    }
}

// ─── Flash Messages Auto-dismiss ─────────────────────────────────────────────
function initFlashMessages() {
    const messages = document.querySelectorAll('.flash-msg');
    messages.forEach(msg => {
        // Click to dismiss
        msg.addEventListener('click', () => {
            msg.style.animation = 'slideOut .3s ease forwards';
            setTimeout(() => msg.remove(), 300);
        });
        // Auto-dismiss after 4 seconds
        setTimeout(() => {
            if (msg.parentElement) {
                msg.style.animation = 'slideOut .3s ease forwards';
                setTimeout(() => msg.remove(), 300);
            }
        }, 4000);
    });

    // Add slideOut animation
    if (!document.getElementById('flash-anim')) {
        const style = document.createElement('style');
        style.id = 'flash-anim';
        style.textContent = `
            @keyframes slideOut {
                to { transform: translateX(120%); opacity: 0; }
            }
        `;
        document.head.appendChild(style);
    }
}

// ─── Quantity Controls ───────────────────────────────────────────────────────
function initQuantityControls() {
    document.querySelectorAll('.qty-control').forEach(ctrl => {
        const minus = ctrl.querySelector('.qty-minus');
        const plus = ctrl.querySelector('.qty-plus');
        const input = ctrl.querySelector('input[name="quantity"]');

        if (minus && plus && input) {
            minus.addEventListener('click', () => {
                let val = parseInt(input.value) || 1;
                if (val > 1) input.value = val - 1;
            });
            plus.addEventListener('click', () => {
                let val = parseInt(input.value) || 1;
                input.value = val + 1;
            });
        }
    });
}

// ─── Sort Select ─────────────────────────────────────────────────────────────
function initSortSelect() {
    const sortSelect = document.getElementById('sort-select');
    if (sortSelect) {
        sortSelect.addEventListener('change', () => {
            const url = new URL(window.location);
            url.searchParams.set('sort', sortSelect.value);
            url.searchParams.set('page', '1');
            window.location = url;
        });
    }
}

// ─── Search Bar ──────────────────────────────────────────────────────────────
function initSearchBar() {
    const form = document.getElementById('search-form');
    if (form) {
        form.addEventListener('submit', (e) => {
            const input = form.querySelector('input[name="search"]');
            if (!input.value.trim()) {
                e.preventDefault();
            }
        });

        const input = form.querySelector('input[name="search"]');
        const autocomplete = document.getElementById('search-autocomplete');
        let debounceTimer;

        if (input && autocomplete) {
            input.addEventListener('input', () => {
                clearTimeout(debounceTimer);
                const query = input.value.trim();

                if (query.length < 2) {
                    autocomplete.style.display = 'none';
                    return;
                }

                debounceTimer = setTimeout(() => {
                    fetch(`/api/search?q=${encodeURIComponent(query)}`)
                        .then(res => res.json())
                        .then(data => {
                            if (data.length > 0) {
                                let html = '';
                                data.forEach(item => {
                                    html += `
                                        <a href="/product/${item.slug}" class="autocomplete-item">
                                            ${item.image_url ? `<img src="${item.image_url}" alt="${item.name}">` : `<div class="autocomplete-no-img"></div>`}
                                            <div class="autocomplete-info">
                                                <div class="autocomplete-title">${item.name}</div>
                                                <div class="autocomplete-price">₹${item.price.toFixed(2)}</div>
                                            </div>
                                        </a>
                                    `;
                                });
                                autocomplete.innerHTML = html;
                                autocomplete.style.display = 'block';
                            } else {
                                autocomplete.innerHTML = '<div class="autocomplete-empty">No products found.</div>';
                                autocomplete.style.display = 'block';
                            }
                        })
                        .catch(err => console.error('Error fetching search results:', err));
                }, 300);
            });

            // Close dropdown when clicking outside
            document.addEventListener('click', (e) => {
                if (!form.parentElement.contains(e.target)) {
                    autocomplete.style.display = 'none';
                }
            });
        }
    }
}

// ─── Add to Cart (AJAX) ─────────────────────────────────────────────────────
function addToCart(productId) {
    const form = document.getElementById('add-to-cart-form');
    if (!form) return;

    const formData = new FormData(form);

    fetch('/cart/add', {
        method: 'POST',
        headers: { 'X-Requested-With': 'XMLHttpRequest' },
        body: formData
    })
        .then(res => res.json())
        .then(data => {
            if (data.success) {
                // Update cart badge
                const badge = document.querySelector('.cart-badge');
                if (badge) {
                    badge.textContent = data.cart_count;
                    badge.style.transform = 'scale(1.3)';
                    setTimeout(() => badge.style.transform = 'scale(1)', 300);
                }
                showToast('Added to cart!', 'success');
            }
        })
        .catch(() => {
            // Fallback: submit form normally
            form.submit();
        });
}

// ─── Toast Notification ──────────────────────────────────────────────────────
function showToast(message, type = 'info') {
    let container = document.querySelector('.flash-messages');
    if (!container) {
        container = document.createElement('div');
        container.className = 'flash-messages';
        document.body.appendChild(container);
    }

    const toast = document.createElement('div');
    toast.className = `flash-msg ${type}`;
    toast.textContent = message;
    container.appendChild(toast);

    toast.addEventListener('click', () => toast.remove());
    setTimeout(() => {
        if (toast.parentElement) {
            toast.style.animation = 'slideOut .3s ease forwards';
            setTimeout(() => toast.remove(), 300);
        }
    }, 3000);
}

// ─── Confirm Delete ──────────────────────────────────────────────────────────
function confirmDelete(formId) {
    if (confirm('Are you sure you want to delete this item? This action cannot be undone.')) {
        document.getElementById(formId).submit();
    }
}
