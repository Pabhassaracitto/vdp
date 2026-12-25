import './styles.css'
import { mountApp } from './app/mount'

const root = document.getElementById('root')
if (!root) throw new Error('Thiếu phần tử #root')

mountApp(root)
