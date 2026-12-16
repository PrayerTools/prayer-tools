// A campaign's landing page, or its between-campaigns page once it has ended.
import { appCampaignPage } from '../../../../../../utils/app-pages'

export default defineEventHandler(event => appCampaignPage(event, ''))
