document.addEventListener('DOMContentLoaded', function () {

    // Sidebar toggle
    var menuToggle  = document.getElementById('menuToggle');
    var sidebar     = document.getElementById('sidebar');
    var topbar      = document.getElementById('topbar');
    var mainContent = document.getElementById('mainContent');

    if (menuToggle && sidebar && topbar && mainContent) {
        menuToggle.addEventListener('click', function () {
            var collapsed = sidebar.classList.toggle('collapsed');
            topbar.classList.toggle('collapsed', collapsed);
            mainContent.classList.toggle('collapsed', collapsed);
        });
    }

    // Mark active nav item by current page filename
    var path = window.location.pathname;
    var page = path.substring(path.lastIndexOf('/') + 1)
                   .replace('.jsp','')
                   .replace('.html','')
                   .toLowerCase();

    var navItems = document.querySelectorAll('.nav-item[data-page]');
    navItems.forEach(function (item) {
        if (item.getAttribute('data-page') === page) {
            item.classList.add('active');
        }
    });

    // Live search filter for tables
    var searchInput = document.getElementById('tableSearch');
    if (searchInput) {
        searchInput.addEventListener('input', function () {
            var q = this.value.toLowerCase().trim();
            var rows = document.querySelectorAll('.data-table tbody tr');
            rows.forEach(function (row) {
                row.style.display = row.textContent.toLowerCase().includes(q) ? '' : 'none';
            });
        });
    }

    // Scroll-to-top button
    var scrollBtn = document.createElement('button');
    scrollBtn.className = 'scroll-top-btn';
    scrollBtn.title = 'Back to top';
    scrollBtn.innerHTML = '&#8679;';
    scrollBtn.setAttribute('aria-label', 'Scroll to top');
    document.body.appendChild(scrollBtn);

    var scrollContainer = mainContent || window;
    var getScrollTop = function () {
        return mainContent ? mainContent.scrollTop : window.pageYOffset;
    };

    (mainContent || window).addEventListener('scroll', function () {
        scrollBtn.classList.toggle('visible', getScrollTop() > 200);
    });

    scrollBtn.addEventListener('click', function () {
        if (mainContent) {
            mainContent.scrollTo({ top: 0, behavior: 'smooth' });
        } else {
            window.scrollTo({ top: 0, behavior: 'smooth' });
        }
    });
});
