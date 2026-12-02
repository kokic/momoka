///|
async fn run_program(
  program : String,
  args : Array[String],
  cwd : String,
) -> Unit raise @core.CliError {
  let command = "\{program} \{args.join(" ")}"
  let result = @process.run(program, args, cwd~) catch {
    err => raise @core.cli_error("failed to run `\{command}`: \{err}")
  }
  let status = result.exit_code
  guard status == 0 else {
    raise @core.cli_error("`\{command}` failed with exit code \{status}")
  }
}
