// Verify generator freshness checks tolerate formatter layout and line-ending
// differences while still rejecting changes to generated wrapper behavior.
module glfwgen

import os

fn test_generation_ignores_formatter_layout_but_rejects_changed_wrapper() {
	root := os.dir(os.dir(@DIR))
	fixture := temporary_directory('glfw-generator-test') or { panic(err) }
	defer { os.rmdir_all(fixture) or {} }
	for name in ['glfw.v', 'glfw_generated.v'] {
		os.cp(os.join_path(root, name), os.join_path(fixture, name)) or { panic(err) }
	}
	for name in ['third_party', 'native'] {
		os.cp_all(os.join_path(root, name), os.join_path(fixture, name), false) or { panic(err) }
	}
	generate(fixture, @VEXE, false) or { panic(err) }
	snapshot := os.join_path(fixture, 'glfw_generated.v')
	source := os.read_file(snapshot) or { panic(err) }
	// Drop layout-only blank lines and use Windows line endings.
	reformatted := source.split_into_lines().filter(it.trim_space() != '').join('\r\n') + '\r\n'
	os.write_file(snapshot, reformatted) or { panic(err) }
	generate(fixture, @VEXE, true) or { panic(err) }
	call := 'return C.glfwGetTime()'
	assert reformatted.count(call) == 1
	os.write_file(snapshot, reformatted.replace(call, call + ' + 1')) or { panic(err) }
	if _ := generate(fixture, @VEXE, true) {
		assert false, 'accepted a changed generated wrapper'
	} else {
		assert err.msg().contains('glfw_generated.v is stale')
	}
}
