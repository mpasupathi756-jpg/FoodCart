// FoodCart Global Theme Engine
(function() {
    function getStoredTheme() {
        return localStorage.getItem('foodcart_theme') || 'light'; // Default to reference food delivery palette
    }

    function applyTheme(theme) {
        const isDark = theme === 'dark';
        if (isDark) {
            document.documentElement.setAttribute('data-theme', 'dark');
            if (document.body) document.body.classList.add('dark-theme');
        } else {
            document.documentElement.removeAttribute('data-theme');
            if (document.body) document.body.classList.remove('dark-theme');
        }

        const icon = document.getElementById('themeToggleIcon');
        if (icon) {
            if (isDark) {
                icon.classList.remove('fa-moon');
                icon.classList.add('fa-sun');
            } else {
                icon.classList.remove('fa-sun');
                icon.classList.add('fa-moon');
            }
        }
    }

    // Apply immediately
    applyTheme(getStoredTheme());

    // Wire toggle button on DOM ready
    document.addEventListener('DOMContentLoaded', function() {
        applyTheme(getStoredTheme());

        const toggleBtn = document.getElementById('themeToggleBtn');
        if (toggleBtn) {
            toggleBtn.addEventListener('click', function() {
                const current = getStoredTheme();
                const next = current === 'dark' ? 'light' : 'dark';
                localStorage.setItem('foodcart_theme', next);
                applyTheme(next);
            });
        }
    });

    window.toggleFoodCartTheme = function() {
        const current = getStoredTheme();
        const next = current === 'dark' ? 'light' : 'dark';
        localStorage.setItem('foodcart_theme', next);
        applyTheme(next);
    };
})();
