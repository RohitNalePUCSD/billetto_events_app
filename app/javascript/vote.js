// Handle voting with AJAX to prevent page scroll
document.addEventListener('DOMContentLoaded', function() {
  // Store scroll position before page unload
  window.addEventListener('beforeunload', function() {
    sessionStorage.setItem('scrollPosition', window.scrollY);
  });

  // Restore scroll position after page load
  const scrollPosition = sessionStorage.getItem('scrollPosition');
  if (scrollPosition) {
    window.scrollTo(0, parseInt(scrollPosition));
    sessionStorage.removeItem('scrollPosition');
  }
});
