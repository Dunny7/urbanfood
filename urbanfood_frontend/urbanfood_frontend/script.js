const API_URL = "http://10.136.165.11:5000"; // cambia si tu IP es diferente

const productGrid = document.getElementById("product-grid");
const comandaTable = document.querySelector("#comanda-table tbody");
const totalElement = document.getElementById("total");
let comanda = [];

async function cargarProductos() {
  const res = await fetch(`${API_URL}/products`);
  const products = await res.json();
  productGrid.innerHTML = "";
  products.forEach(p => {
    const div = document.createElement("div");
    div.className = "product";
    div.innerHTML = `
      <div>${p.name}</div>
      <div>$${p.price}</div>
      <button onclick="agregar(${p.id}, '${p.name}', ${p.price})">Agregar</button>
    `;
    productGrid.appendChild(div);
  });
}

function agregar(id, name, price) {
  const item = comanda.find(i => i.product_id === id);
  if (item) {
    item.quantity++;
    item.subtotal = item.quantity * price;
  } else {
    comanda.push({ product_id: id, name, quantity: 1, subtotal: price });
  }
  renderComanda();
}

function renderComanda() {
  comandaTable.innerHTML = "";
  let total = 0;
  comanda.forEach(item => {
    total += item.subtotal;
    const row = `
      <tr>
        <td>${item.name}</td>
        <td>${item.quantity}</td>
        <td>$${item.subtotal}</td>
      </tr>`;
    comandaTable.innerHTML += row;
  });
  totalElement.textContent = `Total: $${total}`;
}

document.getElementById("registrar").addEventListener("click", async () => {
  if (comanda.length === 0) {
    alert("Agrega productos antes de registrar la venta.");
    return;
  }

  const body = {
    payment_method: "efectivo",
    items: comanda.map(i => ({
      product_id: i.product_id,
      quantity: i.quantity
    }))
  };

  const res = await fetch(`${API_URL}/sales`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(body)
  });

  if (res.ok) {
    const blob = await res.blob();
    const url = window.URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = "comanda.pdf";
    a.click();
    window.URL.revokeObjectURL(url);
    comanda = [];
    renderComanda();
    alert("✅ Venta registrada correctamente");
  } else {
    alert("❌ Error al registrar la venta");
  }
});

cargarProductos();
