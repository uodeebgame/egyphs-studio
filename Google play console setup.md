# **Google play console setup** 

To deploy your Bolt-exported React/Vite repository from GitHub to Firebase Hosting—while ensuring Google Play and AdMob crawlers read app-ads.txt and privacy.html as real static files instead of your React shell—follow this step-by-step setup in Git Bash.

### **1\. Create Your Firebase Project**

> 1. Go to the [Firebase Console](https://console.firebase.google.com/) and click **Create a project** (or **Add project**).  
> 2. Name it egyphs-entertainment (this claims \[https\://egyphs-entertainment.web.app\](https\://egyphs-entertainment.web.app) as your free root domain).  
> 3. Disable Google Analytics for the web hub if you want a 1-click setup, then click **Create project**.  
* *Verification:* You land on the Project Overview dashboard showing egyphs-entertainment in the top-left project selector.

### **2\. Add Compliance & Studio Files to public/**

Vite copies everything inside public/ directly into the root of dist/ untouched, so Firebase serves these exact files to crawlers *before* falling back to React Router.

> 1. Open Git Bash inside your cloned local repository folder and create the static files:  
>    Bash  
>    mkdir \-p public  
>    touch public/app-ads.txt public/privacy.html public/catalog.json

> 2. Populate public/app-ads.txt with your AdMob Publisher ID (replace pub-XXXXXXXXXXXXXXXX with your real 16-digit ID from **AdMob → Settings → Account Information**):  
>    Plaintext  
>    google.com, pub-XXXXXXXXXXXXXXXX, DIRECT, f08c47fec0942fa0

> 3. Populate public/privacy.html with a standalone HTML privacy policy disclosing **Google AdMob** (Advertising ID), **Firebase Analytics**, and **Firebase Crashlytics**. *(Because cleanUrls: true will be enabled next, both /privacy and /privacy.html will serve this static document to Google Play reviewers without JavaScript).*  
> 4. Populate public/catalog.json with your 4 live Play Store titles so your future AI Studio Capacitor wrappers can fetch it dynamically.  
> 5. Run a test build to make sure Vite outputs cleanly to dist/:  
>    Bash  
>    npm install  
>    npm run build  
>    ls \-la dist/

* *Verification:* ls \-la dist/ lists index.html, app-ads.txt, privacy.html, catalog.json, and assets/.

### **3\. Install Firebase CLI & Connect GitHub Auto-Deploy**

> 1. Install the Firebase CLI globally and log in with the Google account that owns your Firebase project:  
>    Bash  
>    npm install \-g firebase-tools  
>    firebase login

> 2. Initialize Firebase Hosting \+ GitHub Actions from your project root:  
>    Bash  
>    firebase init hosting

> 3. Select these exact answers at each CLI prompt:  
   * **Please select an option:** Use an existing project → select egyphs-entertainment  
   * **What do you want to use as your public directory?** dist *(Critical: Bolt/Vite builds to dist, not public)*  
   * **Configure as a single-page app (rewrite all urls to /index.html)?** Yes  
   * **Set up automatic builds and deploys with GitHub?** Yes  
   * **File dist/index.html already exists. Overwrite?** No  
   * **For which GitHub repository would you like to set up a GitHub workflow?** Enter \<your-github-username\>/\<your-repo-name\> (a browser window will open to authorize Firebase with GitHub and automatically store FIREBASE\_SERVICE\_ACCOUNT in your repo secrets).  
   * **Set up the workflow to run a build script before every deploy?** Yes  
   * **What script should be run before every deploy?** npm ci && npm run build  
   * **Set up automatic deployment to your site's live channel when a PR is merged?** Yes  
   * **What is the name of the GitHub branch associated with your site's live channel?** main (or master, matching your repo's default branch).  
* *Verification:* Your root folder now contains .firebaserc, firebase.json, and .github/workflows/firebase-hosting-merge.yml.

### **4\. Harden firebase.json Headers & Clean URLs**

Replace the generated firebase.json with this hardened configuration so app-ads.txt explicitly serves as text/plain, catalog.json allows cross-origin fetches from inside your Android WebViews, and /privacy resolves cleanly without .html:

JSON  
{  
  "hosting": {  
    "public": "dist",  
    "ignore": \[  
      "firebase.json",  
      "\*\*/.\*",  
      "\*\*/node\_modules/\*\*"  
    \],  
    "cleanUrls": true,  
    "headers": \[  
      {  
        "source": "/app-ads.txt",  
        "headers": \[  
          { "key": "Content-Type", "value": "text/plain; charset=utf-8" },  
          { "key": "Cache-Control", "value": "public, max-age=3600" }  
        \]  
      },  
      {  
        "source": "/catalog.json",  
        "headers": \[  
          { "key": "Access-Control-Allow-Origin", "value": "\*" },  
          { "key": "Cache-Control", "value": "public, max-age=3600" }  
        \]  
      }  
    \],  
    "rewrites": \[  
      {  
        "source": "\*\*",  
        "destination": "/index.html"  
      }  
    \]  
  }  
}

### **5\. Deploy & Verify Crawler Endpoints**

> 1. Run your initial live deploy locally (or commit and push to trigger the GitHub Action automatically):  
>    Bash  
>    npm run build && firebase deploy \--only hosting

>    And push the config \+ GitHub Actions workflow to GitHub so every future git push origin main auto-deploys:  
>    Bash  
>    git add .  
>    git commit \-m "chore: configure Firebase Hosting, app-ads.txt, privacy & GitHub auto-deploy"  
>    git push origin main

> 2. Test your live endpoints directly in Git Bash to confirm Firebase isn't accidentally returning index.html (a "soft 404"):  
>    Bash  
>    curl \-I https\://egyphs-entertainment.web.app/app-ads.txt  
>    curl https\://egyphs-entertainment.web.app/app-ads.txt

* *Verification:* curl \-I shows HTTP/2 200 with content-type: text/plain; charset=utf-8, and the second command prints google.com, pub-...—not HTML tags.

### **6\. Link Domain to Google Play Console & AdMob**

> 1. **Optional Custom Domain:** In **Firebase Console → Hosting → Add custom domain**, connect egyphs.com (or keep \[https\://egyphs-entertainment.web.app\](https\://egyphs-entertainment.web.app)—Firebase .web.app is listed on the Public Suffix List, so AdMob verifies egyphs-entertainment.web.app/app-ads.txt as an independent root origin\!).  
> 2. **Google Play Console:** Go to **Setup → Developer page** (and **App content → Privacy policy** per app) and set:  
   * **Developer Website:** \[https\://egyphs-entertainment.web.app\](https\://egyphs-entertainment.web.app)  
   * **Privacy Policy URL:** \[https\://egyphs-entertainment.web.app/privacy\](https\://egyphs-entertainment.web.app/privacy)  
> 3. **Google AdMob:** Wait \~2–24 hours after saving your Google Play Developer Website, then open **AdMob → Apps → View all apps → app-ads.txt** and click **Check for updates**.

**Sources**  
1\. [https\://blog.b7s.dev/lets-docusaurus/](https://blog.b7s.dev/lets-docusaurus/)  
2\. [https\://blog.b7s.dev/lets-docusaurus/](https://blog.b7s.dev/lets-docusaurus/)