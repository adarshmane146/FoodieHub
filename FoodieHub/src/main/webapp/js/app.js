// FoodieHub client-side UI helpers
document.addEventListener("DOMContentLoaded", function () {
    // Auto-dismiss success alerts after 4.5 seconds
    const alerts = document.querySelectorAll(".alert-dismissible.auto-hide");
    alerts.forEach(function (alertEl) {
        setTimeout(function () {
            if (window.bootstrap && bootstrap.Alert) {
                const instance = bootstrap.Alert.getOrCreateInstance(alertEl);
                instance.close();
            }
        }, 4500);
    });

    // Confirm password check on registration form
    const regForm = document.getElementById("registerForm");
    if (regForm) {
        regForm.addEventListener("submit", function (event) {
            const pw = document.getElementById("password");
            const cpw = document.getElementById("confirmPassword");
            if (pw && cpw && pw.value !== cpw.value) {
                event.preventDefault();
                cpw.classList.add("is-invalid");
            } else if (cpw) {
                cpw.classList.remove("is-invalid");
            }
        });
    }
});

function confirmAction(message) {
    return window.confirm(message || "Are you sure?");
}
