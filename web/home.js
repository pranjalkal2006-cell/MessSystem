
const quotes = [
    '"Good food is the foundation of genuine happiness."',
    '"An army marches on its stomach - so does a hostel."',
    '"Food brings people together on many different levels."',
    '"No slot skipped, no hunger left behind."'
];

let quoteIndex = 0;
const quoteEl = document.getElementById("rotating-quote");

if (quoteEl) {
    setInterval(() => {
        quoteIndex = (quoteIndex + 1) % quotes.length;
        quoteEl.style.opacity = 0;

        setTimeout(() => {
            quoteEl.textContent = quotes[quoteIndex];
            quoteEl.style.opacity = 1;
        }, 300);
    }, 3000);
}

function showTab(mealType, button) {

    document.querySelectorAll(".meal-panel").forEach(panel => {
        panel.style.display = "none";
    });

    document.getElementById(mealType).style.display = "grid";

    document.querySelectorAll(".tab-btn").forEach(btn => {
        btn.classList.remove("active");
    });

    if (button) button.classList.add("active");

    selectedItem = null;
    document.getElementById("selectedBar").classList.remove("active");
}

let selectedItem = null;
let selectedSlot = null;

function selectItem(card, name, price, id) {

    document.querySelectorAll(".menu-item-card").forEach(c => {
        c.classList.remove("selected");
    });

    card.classList.add("selected");

    selectedItem = {
        id: id,
        name: name,
        price: price
    };

    document.getElementById("selectedText").textContent =
        name + " - ₹" + price;

    document.getElementById("selectedBar").classList.add("active");
}

async function openSlotPopup() {

    if (!selectedItem) {
        alert("Please select a dish first.");
        return;
    }

    selectedSlot = null;

    const modal = document.getElementById("slotModal");
    const box = document.getElementById("modalContent");

    modal.classList.add("active");
    box.innerHTML = "<p>Loading available slots...</p>";

    try {

        const response = await fetch(
            "SlotListServlet?item_id=" + selectedItem.id
        );

        if (!response.ok) throw new Error("Unable to load slots");

        const data = await response.json();

        let html =
            '<h3>Choose your time slot</h3>' +
            '<p class="modal-item">' +
            selectedItem.name + " - ₹" + selectedItem.price +
            '</p><div class="slot-list">';

        if (!data.slots || data.slots.length === 0) {
            html += "<p>No slots available.</p>";
        }

        data.slots.forEach(s => {

            const full = s.left <= 0;

            html += `
                <button type="button"
                    class="slot-btn ${full ? "full" : ""}"
                    ${full ? "disabled" : ""}
                    data-slot-id="${s.id}"
                    data-slot-label="${s.label}"
                    data-left="${s.left}">

                    <strong>${s.label}</strong>
                    <small>${full ? "FULL" : s.left + " seats left"}</small>
                </button>
            `;
        });

        html += "</div>";
        box.innerHTML = html;

        box.querySelectorAll(".slot-btn:not(.full)")
            .forEach(button => {

                button.addEventListener("click", function () {

                    selectedSlot = {
                        id: this.dataset.slotId,
                        label: this.dataset.slotLabel,
                        left: this.dataset.left
                    };

                    box.querySelectorAll(".slot-btn")
                        .forEach(btn => btn.classList.remove("active"));

                    this.classList.add("active");

                    showBookingForm();
                });
            });

    } catch (error) {

        box.innerHTML =
            "<p>Could not load slots. Please check your server.</p>";

        console.error(error);
    }
}

function showBookingForm() {

    if (!selectedItem || !selectedSlot) return;

    const box = document.getElementById("modalContent");

    box.innerHTML = `
        <h3>Complete Your Booking</h3>

        <div class="booking-summary">
            <p><strong>Selected dish:</strong>
                ${selectedItem.name}</p>

            <p><strong>Price:</strong>
                ₹${selectedItem.price}</p>

            <p><strong>Selected time:</strong>
                ${selectedSlot.label}</p>

            <p><strong>Seats remaining:</strong>
                ${selectedSlot.left}</p>
        </div>

        <form action="BookingServlet" method="post"
              id="bookingForm">

            <input type="hidden" name="itemId"
                   value="${selectedItem.id}">

            <input type="hidden" name="slotId"
                   value="${selectedSlot.id}">

            <label>Full name</label>
            <input type="text" name="studentName"
                   placeholder="Enter your full name"
                   maxlength="100" required>

            <label>Mobile number</label>
            <input type="tel" name="mobile"
                   placeholder="10-digit mobile number"
                   pattern="[0-9]{10}"
                   maxlength="10" required>

            <label>Payment method</label>

            <select name="paymentMethod"
                    id="paymentMethod" required>

                <option value="">Select payment method</option>
                <option value="ONLINE">Online Payment</option>
                <option value="CASH_BEFORE">Cash Before Eating</option>
                <option value="CASH_AFTER">Cash After Eating</option>

            </select>

            <div id="qrSection" style="display:none">

                <h4>Scan Demo QR Code</h4>

                <h2>₹${selectedItem.price}</h2>

                <img
                    src="https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=MESSYSTEM-DEMO-PAYMENT"
                    alt="Demo payment QR code"
                    width="180">

                <p>Demo QR only. No real payment is processed.</p>

            </div>

            <div class="total-box">
                Total Amount: ₹${selectedItem.price}
            </div>

            <button type="submit" class="confirm-btn">
                Confirm Booking
            </button>

        </form>

        <button type="button" class="back-btn"
                onclick="openSlotPopup()">
            Choose Another Slot
        </button>
    `;

    document.getElementById("paymentMethod")
        .addEventListener("change", function () {

            document.getElementById("qrSection").style.display =
                this.value === "ONLINE" ? "block" : "none";
        });
}

function closeModal() {

    document.getElementById("slotModal")
        .classList.remove("active");
}

document.addEventListener("DOMContentLoaded", function () {

    const params = new URLSearchParams(window.location.search);
    
        // Open booking popup when coming from Explore Menu
    const itemId = params.get("item_id");
    const itemName = params.get("item_name");
    const itemPrice = params.get("item_price");

    if (itemId && itemName && itemPrice) {

        selectedItem = {
            id: itemId,
            name: itemName,
            price: itemPrice
        };

        document.getElementById("selectedText").textContent =
            itemName + " - ₹" + itemPrice;

        document.getElementById("selectedBar").classList.add("active");

        openSlotPopup();
    }
    const errors = {
        full: "Sorry! This slot is full. Please choose another slot.",
        details: "Please enter valid student details.",
        invalid: "Invalid booking information.",
        failed: "Booking could not be completed. Please try again."
    };

    const error = params.get("error");

    if (error && errors[error]) {
        alert(errors[error]);
        window.history.replaceState({}, "", "home.jsp");
    }
});
