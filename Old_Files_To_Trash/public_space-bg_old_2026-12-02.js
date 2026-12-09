/**
 * DELTA SYNTH — Dynamic Cosmic Space Background Engine
 * Cyberpunk & Nebula Interactive Starfield
 * Made And Checked By DELTA SYNTH & All Agentic AI Engine
 */

(function () {
  'use strict';

  function initSpaceBackground() {
    let canvas = document.getElementById('space-bg');
    if (!canvas) {
      canvas = document.createElement('canvas');
      canvas.id = 'space-bg';
      canvas.setAttribute('aria-hidden', 'true');
      document.body.prepend(canvas);
    }

    // Set fixed background styles
    canvas.style.position = 'fixed';
    canvas.style.top = '0';
    canvas.style.left = '0';
    canvas.style.width = '100vw';
    canvas.style.height = '100vh';
    canvas.style.zIndex = '-10';
    canvas.style.pointerEvents = 'none';

    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    let width = 0;
    let height = 0;
    let stars = [];
    let nebulae = [];
    let mouse = { x: 0, y: 0, targetX: 0, targetY: 0 };
    let animationFrameId = null;

    const STAR_COUNT = 180;
    const COLORS = [
      'rgba(255, 255, 255, ',    // pure white
      'rgba(255, 85, 51, ',      // DELTA Red / Coral
      'rgba(79, 227, 208, ',     // Cyber Cyan
      'rgba(251, 191, 36, ',     // Golden Yellow
      'rgba(192, 132, 252, '     // Violet / Purple
    ];

    function resize() {
      width = window.innerWidth;
      height = window.innerHeight;
      canvas.width = width * window.devicePixelRatio || width;
      canvas.height = height * window.devicePixelRatio || height;
      ctx.scale(window.devicePixelRatio || 1, window.devicePixelRatio || 1);
    }

    function createStars() {
      stars = [];
      for (let i = 0; i < STAR_COUNT; i++) {
        stars.push({
          x: Math.random() * width,
          y: Math.random() * height,
          size: Math.random() * 1.8 + 0.6,
          baseAlpha: Math.random() * 0.7 + 0.25,
          twinkleSpeed: Math.random() * 0.025 + 0.008,
          phase: Math.random() * Math.PI * 2,
          speedX: (Math.random() - 0.5) * 0.35,
          speedY: (Math.random() - 0.5) * 0.35,
          color: COLORS[Math.floor(Math.random() * COLORS.length)],
          depth: Math.random() * 0.8 + 0.2 // depth for 3D parallax
        });
      }

      nebulae = [
        { x: width * 0.15, y: height * 0.2, radius: 360, color: 'rgba(204, 34, 0, 0.08)', pulseSpeed: 0.005 },
        { x: width * 0.85, y: height * 0.3, radius: 420, color: 'rgba(255, 68, 34, 0.05)', pulseSpeed: 0.007 },
        { x: width * 0.5, y: height * 0.85, radius: 480, color: 'rgba(79, 227, 208, 0.04)', pulseSpeed: 0.004 }
      ];
    }

    function onMouseMove(e) {
      mouse.targetX = (e.clientX - width / 2) * 0.04;
      mouse.targetY = (e.clientY - height / 2) * 0.04;
    }

    let time = 0;
    function render() {
      time += 0.015;

      // Smooth mouse parallax
      mouse.x += (mouse.targetX - mouse.x) * 0.05;
      mouse.y += (mouse.targetY - mouse.y) * 0.05;

      ctx.clearRect(0, 0, width, height);

      // 1. Draw Nebula Glows
      nebulae.forEach(n => {
        const pulse = Math.sin(time * 30 * n.pulseSpeed) * 40;
        const currentRadius = n.radius + pulse;
        const radGrad = ctx.createRadialGradient(
          n.x + mouse.x * 0.3,
          n.y + mouse.y * 0.3,
          10,
          n.x + mouse.x * 0.3,
          n.y + mouse.y * 0.3,
          currentRadius
        );
        radGrad.addColorStop(0, n.color);
        radGrad.addColorStop(1, 'transparent');
        ctx.fillStyle = radGrad;
        ctx.beginPath();
        ctx.arc(n.x + mouse.x * 0.3, n.y + mouse.y * 0.3, currentRadius, 0, Math.PI * 2);
        ctx.fill();
      });

      // 2. Draw & Update Cosmic Stars
      stars.forEach(s => {
        s.phase += s.twinkleSpeed;
        const alpha = s.baseAlpha + Math.sin(s.phase) * 0.28;
        const clampedAlpha = Math.max(0.08, Math.min(1, alpha));

        // Movement
        s.x += s.speedX;
        s.y += s.speedY;

        // Wrap around borders
        if (s.x < 0) s.x = width;
        if (s.x > width) s.x = 0;
        if (s.y < 0) s.y = height;
        if (s.y > height) s.y = 0;

        const posX = s.x + mouse.x * s.depth;
        const posY = s.y + mouse.y * s.depth;

        ctx.fillStyle = s.color + clampedAlpha + ')';
        ctx.beginPath();
        ctx.arc(posX, posY, s.size, 0, Math.PI * 2);
        ctx.fill();

        // Subtle glow for larger stars
        if (s.size > 1.8) {
          ctx.fillStyle = s.color + (clampedAlpha * 0.25) + ')';
          ctx.beginPath();
          ctx.arc(posX, posY, s.size * 2.5, 0, Math.PI * 2);
          ctx.fill();
        }
      });

      animationFrameId = requestAnimationFrame(render);
    }

    window.addEventListener('resize', () => {
      resize();
      createStars();
    });
    window.addEventListener('mousemove', onMouseMove, { passive: true });

    resize();
    createStars();
    render();
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initSpaceBackground);
  } else {
    initSpaceBackground();
  }

  // Provide global constructor fallback for backward compatibility
  window.Starfield = function (id) {
    initSpaceBackground();
  };
})();
