// Keep shader compilation and texture uploads off the UI thread.
let x = .7, y = .5, targetX = x, targetY = y;
let time = 0, previous = 0, frame;
let render, canvas;
function createRenderer(canvas, texture) {
  const gl = canvas.getContext('webgl', { alpha: false, antialias: false, depth: false });
  if (!gl) return;
  const program = gl.createProgram();
  function shader(type, source) {
    const part = gl.createShader(type);
    gl.shaderSource(part, source);
    gl.compileShader(part);
    gl.attachShader(program, part);
    gl.deleteShader(part);
  }
  shader(gl.VERTEX_SHADER, `
    attribute vec2 position;
    varying vec2 uv;
    void main() {
      uv = position * vec2(.5, -.5) + .5;
      gl_Position = vec4(position, 0., 1.);
    }`);
  shader(gl.FRAGMENT_SHADER, `
    precision highp float;
    uniform sampler2D silk;
    uniform float t;
    uniform vec2 pointer;
    varying vec2 uv;
    void main() {
      vec2 d = uv - pointer;
      float proximity = exp(-18. * dot(d,d));
      vec2 p = uv + d * proximity * uv*(1.-uv) * .65;
      float bend = sin(p.x*8. + p.y*4. - t*.72);
      float drift = sin(p.x*12. - p.y*5. + t*.44);
      // Pin the texture at the edges, where the threads leave the screen.
      p += uv*(1.-uv) * vec2(.06*drift, .095*bend + .065*drift);
      float flow = p.x*1.75-p.y;
      float light = pow(max(0.,cos(flow*6.-t*1.6)),12.);
      vec3 fiber = texture2D(silk,p).rgb;
      fiber *= .96 + .11*bend + .35*light + .25*proximity;
      fiber.gb += vec2(.14,.08)*light*fiber.r*fiber.r;
      gl_FragColor = vec4(fiber,1.);
    }`);
  gl.linkProgram(program);
  if (!gl.getProgramParameter(program, gl.LINK_STATUS)) return;
  gl.useProgram(program);
  const position = gl.getAttribLocation(program, 'position');
  const pointer = gl.getUniformLocation(program, 'pointer');
  const clock = gl.getUniformLocation(program, 't');
  gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1,-1, 3,-1, -1,3]), gl.STATIC_DRAW);
  gl.enableVertexAttribArray(position);
  gl.vertexAttribPointer(position, 2, gl.FLOAT, false, 0, 0);
  gl.bindTexture(gl.TEXTURE_2D, gl.createTexture());
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
  gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGB, gl.RGB, gl.UNSIGNED_BYTE, texture);
  texture.close();
  return () => {
    gl.uniform1f(clock, time);
    gl.uniform2f(pointer, x, y);
    gl.drawArrays(gl.TRIANGLES, 0, 3);
  };
}

function animate(now) {
  frame = requestAnimationFrame(animate);
  if (now - previous < 32) return;
  time += Math.min(now - previous, 64) / 1000;
  previous = now;
  x += (targetX - x) * .07;
  y += (targetY - y) * .07;
  render();
}

onmessage = ({ data }) => {
  if (data.pointer) {
    [targetX, targetY] = data.pointer;
    return;
  }
  if (data.canvas) {
    canvas = data.canvas;
    canvas.addEventListener('webglcontextlost', () => postMessage('fallback'));
    render = createRenderer(canvas, data.texture);
    if (!render) {
      postMessage('fallback');
      return;
    }
  }
  if (!render) return;
  if (data.size) {
    [canvas.width, canvas.height] = data.size;
    canvas.getContext('webgl').viewport(0, 0, canvas.width, canvas.height);
    render();
    if (data.canvas) postMessage('ready');
  }
  if ('active' in data) {
    cancelAnimationFrame(frame);
    if (data.active) frame = requestAnimationFrame(animate);
  }
};
