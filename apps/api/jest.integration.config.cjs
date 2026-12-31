/** @type {import('jest').Config} */
module.exports = {
  rootDir: '.',
  testRegex: 'test/.*\\.integration-spec\\.ts$',
  extensionsToTreatAsEsm: ['.ts'],
  moduleNameMapper: {
    '^(\\.{1,2}/.*)\\.js$': '$1',
  },
  transform: {
    '^.+\\.ts$': [
      'ts-jest',
      {
        useESM: true,
        tsconfig: 'tsconfig.test.json',
      },
    ],
  },
  testEnvironment: 'node',
  maxWorkers: 1,
  testTimeout: 30000,
};
