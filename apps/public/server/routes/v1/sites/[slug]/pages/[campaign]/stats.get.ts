// A campaign's stats page.
import { appCampaignPage } from '../../../../../../utils/app-pages'

export default defineEventHandler(event => appCampaignPage(event, 'stats'))
