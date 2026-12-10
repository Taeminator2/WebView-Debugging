let menus = [];
let cart = {};
let discountRate = 0;

async function loadMenu() {
  const response = await fetch('/api/menu');
  if (!response.ok) {
    document.getElementById('message').textContent = '메뉴를 불러오지 못했습니다.';
    return;
  }
  menus = await response.json();
  renderMenu();
}

function renderMenu() {
  const list = document.getElementById('menu-list');
  list.innerHTML = '';
  for (const menu of menus) {
    const options = menu.options ? ` · ${menu.options.join(' / ')}` : '';
    const item = document.createElement('li');
    item.innerHTML = `
      <div class="info">
        <strong>${menu.name}</strong>
        <span>${menu.price.toLocaleString()}원${options}</span>
      </div>
      <div class="stepper">
        <button data-id="${menu.id}" data-delta="-1">−</button>
        <span>${cart[menu.id] || 0}</span>
        <button data-id="${menu.id}" data-delta="1">+</button>
      </div>`;
    list.appendChild(item);
  }
}

function calculateTotal() {
  let total = 0;
  for (const menu of menus) {
    const quantity = cart[menu.id] || 0;
    total += menu.price * quantity;
  }
  return Math.round(total * (1 - discountRate));
}

function updateTotal() {
  document.getElementById('total').textContent = `${calculateTotal().toLocaleString()}원`;
}

function changeQuantity(id, delta) {
  cart[id] = Math.max((cart[id] || 0) + delta, 0);
  updateTotal();
  renderMenu();
}

// Swift → JS
function applyMembership(rate) {
  discountRate = rate;
  document.getElementById('membership').textContent = '멤버십 할인 적용 중';
  updateTotal();
}

function order() {
  const items = menus
    .filter((menu) => cart[menu.id] > 0)
    .map((menu) => ({ name: menu.name, quantity: cart[menu.id] }));
  if (items.length === 0) return;

  const lastOrder = { items, total: calculateTotal() };
  localStorage.setItem('lastOrder', JSON.stringify(lastOrder));

  // JS → Swift
  window.webkit.messageHandlers.order.postMessage(lastOrder);

  cart = {};
  updateTotal();
  renderMenu();
  showLastOrder();
}

function showLastOrder() {
  const saved = localStorage.getItem('lastOrder');
  if (!saved) return;

  const lastOrder = JSON.parse(saved);
  const names = lastOrder.items.map((item) => `${item.name} ${item.quantity}개`).join(', ');
  document.getElementById('last-order').textContent = `최근 주문: ${names} (${lastOrder.total.toLocaleString()}원)`;
}

function showGreeting() {
  document.getElementById('greeting').textContent = `${appInfo.userName}님, 안녕하세요!`;
}

function applyInAppStyle() {
  if (navigator.userAgent.includes('MyCafeApp')) {
    document.body.classList.add('in-app');
  }
}

document.getElementById('menu-list').addEventListener('click', (event) => {
  const button = event.target.closest('button');
  if (!button) return;
  changeQuantity(Number(button.dataset.id), Number(button.dataset.delta));
});
document.getElementById('order-button').addEventListener('click', order);

applyInAppStyle();
loadMenu();
showLastOrder();
showGreeting();
