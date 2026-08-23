const puppeteer = require('puppeteer');

(async () => {
  try {
    const browser = await puppeteer.launch({ headless: 'new', args: ['--no-sandbox'] });
    const page = await browser.newPage();
    
    page.on('console', msg => console.log('CONSOLE LOG:', msg.text()));
    page.on('pageerror', error => console.log('PAGE ERROR:', error.message));
    page.on('requestfailed', request => {
      console.log('REQUEST FAILED:', request.url(), request.failure()?.errorText || 'Unknown error');
    });

    console.log("Navigating to https://suraj-portfolio-cfdff.web.app/ ...");
    await page.goto('https://suraj-portfolio-cfdff.web.app/', { waitUntil: 'networkidle0', timeout: 30000 });
    
    console.log("Waiting 5 seconds for flutter to load...");
    await new Promise(r => setTimeout(r, 5000));
    
    console.log("Done checking.");
    await browser.close();
  } catch(e) {
    console.error("Puppeteer error:", e);
  }
})();
