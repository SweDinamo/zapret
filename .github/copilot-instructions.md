# Zapret Repository

**ALWAYS follow these instructions first.** Only fallback to additional search and context gathering if the information in these instructions is incomplete or found to be in error.

Zapret is a documentation repository about Zapret and OpenWrt, built as a Jekyll static site and deployed via GitHub Pages. The repository contains minimal content and uses the `jekyll-theme-minimal` theme.

## Working Effectively

### Environment Setup
- Install Ruby and development tools:
  ```bash
  # Ruby should already be available on most systems
  ruby --version  # Should be 3.0+
  gem --version   # Should be 3.0+
  ```

- Install Jekyll and required dependencies:
  ```bash
  # Install with user permissions to avoid permission issues
  gem install --user-install jekyll bundler jekyll-theme-minimal
  
  # Add gem bin directory to PATH
  export PATH="$HOME/.local/share/gem/ruby/3.2.0/bin:$PATH"
  
  # Verify installation
  jekyll --version  # Should show Jekyll 4.4+
  ```

### Building and Development
- **Build the site** (NEVER CANCEL - completes in <5 seconds):
  ```bash
  # Basic build
  jekyll build
  
  # Verbose build for debugging
  jekyll build --verbose
  ```

- **Development server** (NEVER CANCEL - starts in <10 seconds):
  ```bash
  # Start development server
  jekyll serve --host 0.0.0.0 --port 4000
  
  # Alternative port if 4000 is busy
  jekyll serve --host 0.0.0.0 --port 8080
  ```

- **With Bundler** (recommended for consistency):
  ```bash
  # Create Gemfile first
  cat > Gemfile << 'EOF'
source "https://rubygems.org"
gem "jekyll", "~> 4.4"
gem "jekyll-theme-minimal"
group :jekyll_plugins do
  gem "jekyll-seo-tag"
end
EOF
  
  # Install dependencies - takes 30-60 seconds, NEVER CANCEL
  bundle install --path vendor/bundle
  
  # Build and serve with bundle
  bundle exec jekyll build
  bundle exec jekyll serve --host 0.0.0.0 --port 4000
  ```

## Content Creation

### Creating Pages
- **All content files MUST have YAML front matter** to be processed by Jekyll:
  ```markdown
  ---
  layout: default
  title: Page Title
  ---
  
  # Your content here
  Content goes here in Markdown format.
  ```

- **Home page**: Create `index.md` (not `index.html`) for the main page
- **Additional pages**: Create `.md` files in the root or subdirectories

### Repository Structure
```
/home/runner/work/zapret/zapret/
├── _config.yml           # Jekyll configuration (theme: jekyll-theme-minimal)
├── README.md            # Basic repository description (not processed by Jekyll)
├── index.md             # Main site page (when created)
├── _site/               # Generated site (ignored by git)
└── .github/
    └── workflows/
        └── jekyll-gh-pages.yml  # GitHub Pages deployment
```

## Validation

### Manual Testing Requirements
**ALWAYS perform these validation steps after making content changes:**

1. **Build test**:
   ```bash
   jekyll build
   # Verify no errors and _site/ directory is created
   ls -la _site/
   ```

2. **Development server test**:
   ```bash
   jekyll serve --host 0.0.0.0 --port 8080 &
   SERVER_PID=$!
   sleep 5
   
   # Test site accessibility
   curl -s http://localhost:8080/ | head -10
   
   # Clean up
   kill $SERVER_PID
   ```

3. **Content verification**: 
   - Verify HTML files are generated in `_site/` directory
   - Check that Markdown content is properly converted to HTML
   - Ensure all pages have proper Jekyll theme styling

### GitHub Pages Deployment
- **Automatic deployment**: GitHub Actions workflow triggers on pushes to `main` branch
- **Deployment time**: Usually completes within 2-3 minutes
- **Live site**: Available at `https://swedinamo.github.io/zapret/` (when GitHub Pages is configured)

## Common Tasks

### Adding New Documentation
1. Create a new `.md` file with proper front matter
2. Build and test locally: `jekyll build && jekyll serve`
3. Verify content renders correctly in browser
4. Commit and push - GitHub Pages will deploy automatically

### Troubleshooting

#### Jekyll won't build
- **Missing theme error**: Install with `gem install --user-install jekyll-theme-minimal`
- **Permission errors**: Use `--user-install` flag with gem commands
- **PATH issues**: Ensure gem bin directory is in PATH

#### Site not rendering properly
- **Missing front matter**: All `.md` files need YAML front matter to be processed
- **Theme not loading**: Verify `jekyll-theme-minimal` is installed and specified in `_config.yml`

#### Development server issues
- **Port conflicts**: Use alternative port with `--port 8080`
- **Host binding**: Always use `--host 0.0.0.0` for accessibility

### Build Times and Expectations
- **Jekyll installation**: 5-15 seconds (NEVER CANCEL - gems install quickly)
- **Site build**: <1 second (NEVER CANCEL - extremely fast for this minimal site)
- **Development server startup**: <5 seconds (NEVER CANCEL - starts quickly)
- **Bundle install**: 15-30 seconds first time (NEVER CANCEL - measured at ~19 seconds)

### File Locations
- **Theme files**: Located in gem installation directory, viewable with `bundle show jekyll-theme-minimal`
- **Generated site**: Always in `_site/` directory (ignored by git)
- **Configuration**: `_config.yml` in repository root

## Important Notes
- **NEVER** commit `_site/`, `vendor/`, or `.bundle/` directories - they are build artifacts
- **ALWAYS** test content changes locally before pushing
- **Git ignore**: The repository has proper `.gitignore` for Jekyll artifacts
- **Theme limitations**: The minimal theme has basic styling - customization requires CSS overrides in `assets/css/style.scss`