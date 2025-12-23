//import {NativeModules} from 'react-native'
//
//const {RNSkegn} = NativeModules
//
//export default RNSkegn

/**
 * @format
 */

import {AppRegistry} from 'react-native';
//import App from './App';
import RnSkegnH5 from './RnSkegnH5';
import {name as appName} from './app.json';

//AppRegistry.registerComponent(appName, () => App);
AppRegistry.registerComponent(appName, () => RnSkegnH5);
