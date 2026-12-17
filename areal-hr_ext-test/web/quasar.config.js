const { configure } = require('quasar/wrappers');
module.exports = configure(function () {
  return {
    boot: [],
    css: [],
    extras: ['roboto-font', 'material-icons'],
    build: { vueRouterMode: 'history' },
    devServer: {
      port: 9000,
      proxy: { '/api': { target: 'http://localhost:3000', changeOrigin: true } }
    },
    framework: { plugins: ['Notify', 'Dialog', 'Loading'] }
  };
});
