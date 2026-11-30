///|
async fn run_fix_request() -> Unit raise @core.CliError {
  let cwd = absolute_path(".")
  run_program("moon", ["fix"], cwd)
  run_program("moon", ["fmt"], cwd)

  let scripts = []
  @fs.walk(
    cwd,
    async fn(dir, names) {
      for name in names {
        if name.has_suffix(".mbtx") {
          let path = @path.Path::join(dir, name).to_string()
          if @fs.kind(path, follow_symlink=false) is Regular {
            scripts.push(path)
          }
        }
      }
    },
    exclude=path => {
      path != cwd &&
      @path.Path::basename(path) is (".git" | ".mooncakes" | "_build")
    },
  ) catch {
    err =>
      raise @core.cli_error("failed to list .mbtx scripts in \{cwd}: \{err}")
  }
  scripts.sort()
  for path in scripts {
    run_program("moon", ["fix", path], cwd)
    run_program("moon", ["fmt", path], cwd)
  }
}
