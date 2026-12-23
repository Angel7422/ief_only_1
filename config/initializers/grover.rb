Grover.configure do |config|
  config.options = {
    executable_path: "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
    launch_args: ["--no-sandbox"],
    print_background: true,
    prefer_css_page_size: true
  }
end