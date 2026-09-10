const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

const TARGET_URL = 'http://localhost:5173';

(async () => {
  console.log('Starting navigation verification...');

  const browser = await chromium.launch({ headless: false, slowMo: 100 });
  const page = await browser.newPage();

  // Set viewport to see content clearly
  await page.setViewportSize({ width: 1280, height: 800 });

  try {
    // === TEST 1: Dashboard (index.html) ===
    console.log('\n=== DASHBOARD (index.html) ===');
    await page.goto(TARGET_URL, { waitUntil: 'networkidle' });

    // Wait for content to render
    await page.waitForTimeout(2000);

    // Get page title
    const dashboardTitle = await page.title();
    console.log('Page Title:', dashboardTitle);

    // Check for nav and get active nav link
    const navLinks = await page.locator('nav a').all();
    console.log('Found nav links:', navLinks.length);

    let activeNav = '';
    for (const link of navLinks) {
      const href = await link.getAttribute('href');
      const classList = await link.evaluate(el => el.className);
      console.log(`  - Link: ${href}, Classes: ${classList}`);
      if (classList.includes('active')) {
        activeNav = href;
      }
    }
    console.log('Active nav link:', activeNav || 'index.html (root)');

    // Check for canvas and scene rendering
    const canvasExists = await page.locator('canvas').count();
    console.log('Canvas element found:', canvasExists > 0);

    // Check for UI root
    const uiRoot = await page.locator('#ui-root').count();
    console.log('UI root found:', uiRoot > 0);

    // Check for glassmorphic panels (from previous tasks)
    const panels = await page.locator('[class*="panel"], [class*="glass"]').count();
    console.log('Glassmorphic panels found:', panels);

    // Get console errors
    let consoleErrors = [];
    page.on('console', msg => {
      if (msg.type() === 'error') {
        consoleErrors.push(msg.text());
      }
    });

    // Take first dashboard screenshot
    await page.screenshot({ path: '/tmp/01-dashboard-1.png', fullPage: false });
    console.log('Screenshot 1 saved: /tmp/01-dashboard-1.png');

    // Wait a few seconds and take another screenshot to verify movement
    await page.waitForTimeout(3000);
    await page.screenshot({ path: '/tmp/02-dashboard-2.png', fullPage: false });
    console.log('Screenshot 2 saved (movement check): /tmp/02-dashboard-2.png');

    // === TEST 2: Upload Page ===
    console.log('\n=== UPLOAD PAGE (upload.html) ===');
    await page.goto(`${TARGET_URL}/upload.html`, { waitUntil: 'networkidle' });
    await page.waitForTimeout(1500);

    const uploadTitle = await page.title();
    console.log('Page Title:', uploadTitle);

    // Check active nav
    let uploadActiveNav = '';
    const uploadNavLinks = await page.locator('nav a').all();
    for (const link of uploadNavLinks) {
      const href = await link.getAttribute('href');
      const classList = await link.evaluate(el => el.className);
      if (classList.includes('active')) {
        uploadActiveNav = href;
      }
    }
    console.log('Active nav link:', uploadActiveNav);

    // Check for page content
    const uploadHeading = await page.locator('h1, h2').first();
    const uploadHeadingText = await uploadHeading.textContent().catch(() => 'Not found');
    console.log('Page heading:', uploadHeadingText);

    const uploadInput = await page.locator('input[type="file"]').count();
    console.log('File input found:', uploadInput > 0);

    await page.screenshot({ path: '/tmp/03-upload.png', fullPage: false });
    console.log('Screenshot saved: /tmp/03-upload.png');

    // === TEST 3: Cameras Page ===
    console.log('\n=== CAMERAS PAGE (cameras.html) ===');
    await page.goto(`${TARGET_URL}/cameras.html`, { waitUntil: 'networkidle' });
    await page.waitForTimeout(1500);

    const camerasTitle = await page.title();
    console.log('Page Title:', camerasTitle);

    // Check active nav
    let camerasActiveNav = '';
    const camerasNavLinks = await page.locator('nav a').all();
    for (const link of camerasNavLinks) {
      const href = await link.getAttribute('href');
      const classList = await link.evaluate(el => el.className);
      if (classList.includes('active')) {
        camerasActiveNav = href;
      }
    }
    console.log('Active nav link:', camerasActiveNav);

    // Check for camera grid
    const cameraHeading = await page.locator('h1, h2').first();
    const cameraHeadingText = await cameraHeading.textContent().catch(() => 'Not found');
    console.log('Page heading:', cameraHeadingText);

    const cameraFeeds = await page.locator('[class*="feed"], [class*="camera"]').count();
    console.log('Camera feed elements found:', cameraFeeds);

    await page.screenshot({ path: '/tmp/04-cameras.png', fullPage: false });
    console.log('Screenshot saved: /tmp/04-cameras.png');

    // === TEST 4: Issues Page ===
    console.log('\n=== ISSUES PAGE (issues.html) ===');
    await page.goto(`${TARGET_URL}/issues.html`, { waitUntil: 'networkidle' });
    await page.waitForTimeout(1500);

    const issuesTitle = await page.title();
    console.log('Page Title:', issuesTitle);

    // Check active nav
    let issuesActiveNav = '';
    const issuesNavLinks = await page.locator('nav a').all();
    for (const link of issuesNavLinks) {
      const href = await link.getAttribute('href');
      const classList = await link.evaluate(el => el.className);
      if (classList.includes('active')) {
        issuesActiveNav = href;
      }
    }
    console.log('Active nav link:', issuesActiveNav);

    // Check for issues content
    const issuesHeading = await page.locator('h1, h2').first();
    const issuesHeadingText = await issuesHeading.textContent().catch(() => 'Not found');
    console.log('Page heading:', issuesHeadingText);

    const issueItems = await page.locator('[class*="issue"], [class*="row"], [class*="item"]').count();
    console.log('Issue/item elements found:', issueItems);

    const filterButtons = await page.locator('button, [role="button"]').count();
    console.log('Interactive elements found:', filterButtons);

    await page.screenshot({ path: '/tmp/05-issues.png', fullPage: false });
    console.log('Screenshot saved: /tmp/05-issues.png');

    // === NAVIGATION VERIFICATION ===
    console.log('\n=== NAVIGATION VERIFICATION SUMMARY ===');
    console.log('Dashboard active nav:', activeNav || 'index.html');
    console.log('Upload active nav:', uploadActiveNav);
    console.log('Cameras active nav:', camerasActiveNav);
    console.log('Issues active nav:', issuesActiveNav);

    // Verify navigation consistency
    const navLooksCorrect = (uploadActiveNav === 'upload.html' || uploadActiveNav?.includes('upload')) &&
                           (camerasActiveNav === 'cameras.html' || camerasActiveNav?.includes('cameras')) &&
                           (issuesActiveNav === 'issues.html' || issuesActiveNav?.includes('issues'));

    console.log('Navigation highlighting appears correct:', navLooksCorrect);

    if (consoleErrors.length > 0) {
      console.log('\nCONSOLE ERRORS DETECTED:');
      consoleErrors.forEach(err => console.log('  -', err));
    } else {
      console.log('\nNo console errors detected');
    }

    console.log('\n✓ All screenshots saved to /tmp/');

  } catch (error) {
    console.error('Error during navigation:', error.message);
  } finally {
    await browser.close();
  }
})();
