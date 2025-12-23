/**
 * Sample React Native App
 * https://github.com/facebook/react-native
 * @flow
 */
 
import React, { Component } from 'react';
import {
  AppRegistry,
  StyleSheet,
  Text,
  NativeModules,
  View,
  TouchableOpacity,
  PermissionsAndroid,
  ToastAndroid,
  NativeEventEmitter,
} from 'react-native';

const {RNSkegn} = NativeModules
const RNSkegnEmitter = new NativeEventEmitter(RNSkegn)


RNSkegn.skegnNew("native","userid",(ret)=>{
  console.log('RNSkegn.skegnNew', ret)
  if (!ret) {
    console.log('SkegnNewError', ret)
  }
})
global.Recorder = RNSkegn

export default class RnSkegnH5 extends Component {
	constructor(props) {
    super(props);
    this.state = {
        refText: 'Please read this text aloud',
        recordButtonText: 'Start recording',
        replayButtonText: 'Start playback',
        overall: '',
    }
  }
  componentDidMount() {
    this.subscription = RNSkegnEmitter.addListener("onScore", (res)=>{
      let resultObj = JSON.parse(res)
        if(resultObj.hasOwnProperty('result')) {
          this.setState({
            overall: resultObj.result.overall
          })
        } else {
          this.setState({
            overall: resultObj['errId'] + "," + resultObj['error']
          })
        }
    });
  }

  componentWillUnmount() {
    this.subscription.remove();
  }

  render() {
  
    var Globle="null";
    
    return (
      
      <View style={styles.container}>
        <Text style={styles.welcome} >
          {this.state.refText}
        </Text>
        <Text style={styles.result} >
          score:{this.state.overall}
        </Text>
        <TouchableOpacity style={styles.button1} onPress={this.call_button_record.bind(this)}>
          <Text style={styles.welcome}>{this.state.recordButtonText}</Text>
        </TouchableOpacity>
        <TouchableOpacity style={styles.button1} onPress={this.call_button_playback.bind(this)}>
          <Text style={styles.welcome}>{this.state.replayButtonText}</Text>
        </TouchableOpacity>
      </View>
    );
  }

  show(data) {
    ToastAndroid.show(data,ToastAndroid.SHORT)
  }

  async requestMultiplePermission() {
    try {
        const permissions = [
            //PermissionsAndroid.PERMISSIONS.INTERNET,
            //PermissionsAndroid.PERMISSIONS.ACCESS_NETWORK_STATE,
            //PermissionsAndroid.PERMISSIONS.ACCESS_WIFI_STATE,
            PermissionsAndroid.PERMISSIONS.RECORD_AUDIO,
            PermissionsAndroid.PERMISSIONS.WRITE_EXTERNAL_STORAGE
        ]


        const granteds = await PermissionsAndroid.requestMultiple(permissions)

        var data = "Do you agree to the recording permission: "
        if (granteds["android.permission.RECORD_AUDIO"] === "granted") {
            data = data + "Yes\n"
        } else {
            data = data + "No\n"
        }
        data = data+"Do you agree to the storage permission: "
        if (granteds["android.permission.WRITE_EXTERNAL_STORAGE"] === "granted") {
            data = data + "Yes\n"
        } else {
            data = data + "No\n"
        }
        this.show(data)
    } catch (err) {
        this.show(err.toString())
    }
  }
  

  call_button_record(){
    if(this.state.recordButtonText == 'Start recording') {
     this.requestMultiplePermission();
      console.log("Start recording")

      this.call_button_skegn_start(this)
    } else {
      console.log("Stop recording")
      this.call_button_skegn_stop(this)
    }
  }

  call_button_playback(){
    Recorder.skegnPlayBack()
  }

  call_button_skegn_start(_this){
    var startParams = {};
    startParams.coreType = "sent.eval";
    startParams.refText = _this.state.refText;

    Recorder.skegnStart(startParams)
    /* Recorder.skegnStart(startParams).then((res)=>{
        let resultObj = JSON.parse(res)
        if(resultObj.hasOwnProperty('result')) {
          _this.setState({
            overall: resultObj.result.overall
          })
        } else {
          _this.setState({
            overall: resultObj['errId'] + "," + resultObj['error']
          })
        }
        
    }, (errorMsg)=> {
      this.show(errorMsg)
    }) */
    _this.setState({
      recordButtonText: 'Stop recording'
    })
  }

  call_button_skegn_stop(_this){
    Recorder.skegnStop()
    _this.setState({
      recordButtonText: 'Start recording'
    })
  }
 
 
}
 
const styles = StyleSheet.create({
  container: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
    backgroundColor: '#F5FCFF',
  },
  button1:{
    height: 40,
    width: 100,
    marginTop:1,
    backgroundColor:'gray',
    
    },
  welcome: {
    fontSize: 20,
    textAlign: 'center',
    margin: 10,
  },
  buttons: {
    borderTopWidth: 1,
    borderTopColor: 'gray',
    flex: 2,
    justifyContent: 'center',
    alignItems: 'center',
    backgroundColor: '#F5FCFF',
  },
  instructions: {
    textAlign: 'center',
    color: '#333333',
    marginBottom: 5,
  },
});