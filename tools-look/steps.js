		const waiting = programs.map((one, at) => ({one, at, size: one[1].reduce((sum, piece) => sum + pieces[piece].length, 0)}));
		if (window.lookOrder === 'longest') { waiting.sort((a, b) => b.size - a.size); }
		window.built = [];
		let building = [];
		const all = waiting.length;
		const began = performance.now();
		(function look() {
			building = building.filter((it) => {
				if (!it.program) {
					if (!it.shaders.every((one) => gl.getShaderParameter(one, ahead.COMPLETION_STATUS_KHR))) { return true; }
					it.compiled = performance.now();
					it.program = gl.createProgram();
					it.shaders.forEach((one) => gl.attachShader(it.program, one));
					gl.linkProgram(it.program);
					it.asked = performance.now();
					return true;
				}
				if (!gl.getProgramParameter(it.program, ahead.COMPLETION_STATUS_KHR)) { return true; }
				gl.getProgramParameter(it.program, gl.LINK_STATUS);
				built.push([it.at, it.size, Math.round(it.start - began), Math.round(it.compiled - it.start), Math.round(it.asked - it.compiled), Math.round(performance.now() - it.asked)]);
				gl.deleteProgram(it.program);
				it.shaders.forEach((one) => gl.deleteShader(one));
				return false;
			});
			while (building.length < window.lookAtOnce && waiting.length > 0) {
				const it = waiting.shift();
				it.start = performance.now();
				it.shaders = [shader(gl.VERTEX_SHADER, it.one[0]), shader(gl.FRAGMENT_SHADER, it.one[1])];
				building.push(it);
			}
			loading.made(1 - (waiting.length + building.length) / all);
			if (building.length > 0) {
				setTimeout(look, 15);
			} else {
				window.builtIn = performance.now() - began;
				over();
			}
		})();
	}).catch(over);
