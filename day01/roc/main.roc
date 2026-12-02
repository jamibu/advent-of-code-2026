app [main!] {
	cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
	roc: "0.1.0",
}

import cli.Stdout
import cli.Path

Counter : { num : U32, count : U32 }

count_numbers = |contents| {
	contents
		.split_on("\n")
		.map(|line| line.trim())
		.keep_if(|text| text != "")
		.map_try(U32.from_str)
		.map_ok(|nums| nums.fold(Dict.empty(), |counts, n| counts.insert(n, (counts.get(n) ?? 0) + 1)))
}

main! = |_args| {
	contents = Path.read_utf8!("../example.txt")?
	counts = count_numbers(contents)?
	for pair in counts.to_list() {
		Stdout.line!("${U32.to_str(pair.0)}: ${U32.to_str(pair.1)}")?
	}
	Ok({})
}
